MedicBoard = {}

--@ The window of the medics. Whoever has it open gets everything once and then only what changed, all of them the same message

local Board, Down, Medics, Dispatch, Records, Blacklist = MedicBoard, MedicDown, MedicMedics, MedicDispatch, MedicRecords, MedicBlacklist
local Wire = MedicWire

local features <const>, settings <const> = Medics.book.features, Medics.book.settings
local any <const> = (features.dispatch or features.history or features.stats or features.blacklist) and true or false

--@ { [playerId] = true } who has it open
local viewers = {}
--@ What they know: { cases = { [n] = { row, key } }, medics = { [id] = { row, key } }, moves = { [id] = { x, y, h } }, info, infoKey }
local known = nil
local queued = false

local function keyOf(row)
    local out = {}
    for i = 1, 16 do
        local value = row[i]
        out[i] = type(value) == "table" and table.concat(value, ",") or tostring(value)
    end
    return table.concat(out, "|")
end

local function look()
    local now = { cases = {}, medics = {}, moves = {} }
    if not features.dispatch then
        return now
    end
    for _, job in pairs(Dispatch.jobs()) do
        local crew = {}
        for i, work in ipairs(job.crew) do
            crew[i] = work.id
        end
        local row = Wire.case.pack({
            n = job.n, name = job.patients[1].name, x = math.floor(job.x), y = math.floor(job.y), zone = job.zone, till = Dispatch.till(job), called = job.called, calls = job.calls,
            count = #job.patients, want = job.want, medics = crew, asked = job.offer and job.offer.id or nil, number = job.phone, marked = Dispatch.marked(job) or nil, note = job.note,
        })
        now.cases[job.n] = { row = row, key = keyOf(row) }
    end
    for medicId in pairs(Medics.all()) do
        local player = Config.FrameworkPlayer(medicId)
        if player then
            local state, since, job, place = Dispatch.state(medicId)
            local row = Wire.medic.pack({
                id = medicId, name = player.name(), state = Wire.STATE[state], since = since, case = job and job.n or nil, place = place, zone = Dispatch.zoneOf(medicId),
                till = state == "asked" and os.time() + math.max(0, (job.offer.till - GetGameTimer()) // 1000) or nil,
            })
            local key = keyOf(row)
            local before = known and known.medics[medicId]
            --@ The clock of a question can be one second off from look to look
            if before and state == "asked" and before.row[3] == row[3] and before.row[5] == row[5] then
                row[8] = before.row[8]
                key = keyOf(row)
            end
            now.medics[medicId] = { row = row, key = key }
            local at = Down.coords(medicId)
            if at then
                now.moves[medicId] = { math.floor(at.x), math.floor(at.y), math.floor(GetEntityHeading(GetPlayerPed(medicId))) }
            end
        end
    end
    local cases, average = Records.today()
    now.info = { Dispatch.auto(), cases, average or false }
    now.infoKey = keyOf(now.info)
    return now
end

local function changes(before, after)
    local rows, gone = {}, {}
    for id, entry in pairs(after) do
        if not before[id] or before[id].key ~= entry.key then
            rows[#rows + 1] = entry.row
        end
    end
    for id in pairs(before) do
        if not after[id] then
            gone[#gone + 1] = id
        end
    end
    return #rows > 0 and rows or nil, #gone > 0 and gone or nil
end

--@ { id, x, y, heading, id, ... } of everybody who moved
local function moved(before, after)
    local list = {}
    for id, at in pairs(after) do
        local old = before[id]
        if not old or old[1] ~= at[1] or old[2] ~= at[2] or math.abs(old[3] - at[3]) > 5 then
            for _, value in ipairs({ id, at[1], at[2], at[3] }) do
                list[#list + 1] = value
            end
        else
            after[id] = old
        end
    end
    return #list > 0 and list or nil
end

--@ What changed since the last time, to everybody who has it open
local function push()
    if not next(viewers) then
        known = nil
        return
    end
    local now = look()
    local before = known or { cases = {}, medics = {}, moves = {} }
    known = now
    local message = {}
    message.cases, message.over = changes(before.cases, now.cases)
    message.medics, message.left = changes(before.medics, now.medics)
    message.moves = moved(before.moves, now.moves)
    message.info = now.infoKey ~= before.infoKey and now.info or nil
    if next(message) == nil then
        return
    end
    message.now = os.time()
    for playerId in pairs(viewers) do
        TriggerClientEvent("raven_ambulance:board", playerId, message)
    end
end

--@ Something happened. Everything of the same moment goes out together
function Board.changed()
    if queued or not next(viewers) then
        return
    end
    queued = true
    SetTimeout(50, function()
        queued = false
        push()
    end)
end

---@return boolean ok, string|nil why
function Board.open(playerId)
    if not any or not Medics.is(playerId) then
        return false, "not_medic"
    elseif Down.of(playerId) then
        return false, "not_now"
    end
    push()
    viewers[playerId] = true
    known = known or look()
    local all = { cases = {}, medics = {}, moves = {}, info = known.info, now = os.time(), full = true }
    for _, entry in pairs(known.cases) do
        all.cases[#all.cases + 1] = entry.row
    end
    for id, entry in pairs(known.medics) do
        all.medics[#all.medics + 1] = entry.row
        local at = known.moves[id]
        for _, value in ipairs(at and { id, at[1], at[2], at[3] } or {}) do
            all.moves[#all.moves + 1] = value
        end
    end
    local player = Config.FrameworkPlayer(playerId)
    all.me = { playerId, features.dispatch and Dispatch.leads(playerId) or false, Blacklist.may(player) }
    TriggerClientEvent("raven_ambulance:board", playerId, all)
    return true
end

function Board.close(playerId)
    viewers[playerId] = nil
end

local function shut(playerId)
    if viewers[playerId] then
        viewers[playerId] = nil
        TriggerClientEvent("raven_ambulance:board", playerId, false)
    end
end

--@ Everything a medic does in the window
---@return boolean ok, string|nil why
function Board.run(playerId, code, a, b)
    local op = Wire.OPS[math.tointeger(code) or 0]
    if not op then
        Config.FrameworkFlag(playerId, "pressed something in the dispatch that does not exist")
        return false, "not_now"
    elseif op == "close" then
        Board.close(playerId)
        return true
    elseif not Medics.is(playerId) then
        local player = Config.FrameworkPlayer(playerId)
        if player and not settings.jobs[player.job or ""] then
            Config.FrameworkFlag(playerId, "asked for something only medics do")
        end
        return false, "not_medic"
    elseif op == "open" then
        return Board.open(playerId)
    elseif not features.dispatch then
        return false, "not_now"
    end
    local ok, why
    if op == "enter" then
        ok, why = Dispatch.enter(playerId)
    elseif op == "leave" then
        ok, why = Dispatch.quit(playerId)
    elseif op == "take" then
        ok, why = Dispatch.take(playerId, a)
    elseif op == "pass" then
        ok, why = Dispatch.pass(playerId)
    elseif op == "release" then
        ok, why = Dispatch.release(playerId, "gave_up")
    elseif op == "more" then
        ok, why = Dispatch.more(playerId)
    elseif op == "send" then
        ok, why = Dispatch.send(playerId, a, b)
    elseif op == "auto" then
        ok, why = Dispatch.setAuto(playerId, a)
    elseif op == "zone" then
        ok, why = Dispatch.setZone(playerId, a)
    end
    Board.changed()
    return ok, why
end

local function blacklist(player)
    local rows = {}
    for identifier, entry in pairs(Blacklist.all()) do
        rows[#rows + 1] = Wire.mark.pack({ who = Records.number(identifier), name = entry.name, reason = entry.reason, by = entry.byName, at = entry.at })
    end
    return { rows = rows, may = Blacklist.may(player) }
end

--@ Who is meant by a new entry: a player id, a case that is open, or somebody out of an old case
local function meant(options)
    local job = Dispatch.jobs()[math.tointeger(options.case) or 0]
    if job then
        return job.patients[1].identifier, job.patients[1].name
    end
    local other = Config.FrameworkPlayer(math.tointeger(tonumber(options.id)))
    if other then
        return other.identifier, other.name()
    end
    local identifier = Records.person(options.who)
    return identifier, identifier and type(options.name) == "string" and options.name or identifier
end

--@ What a page of the window shows. Waits for the database
---@param options table { mine, failed, zone, span, medic, ended, id } or { span } or { id, case, who, name, reason }
---@return table|nil answer, string|nil why
function Board.page(playerId, code, options)
    local page, player = Wire.PAGES[math.tointeger(code) or 0], Config.FrameworkPlayer(playerId)
    if not page or type(options) ~= "table" then
        Config.FrameworkFlag(playerId, "asked for a page of the dispatch that does not exist")
        return nil, "not_now"
    elseif not player or not Medics.is(playerId) then
        return nil, "not_medic"
    end
    if page == "history" and features.history then
        local rows, more = Records.history(playerId, options)
        return { rows = rows, more = more }
    elseif page == "stats" and features.stats then
        return { rows = Records.stats(options) }
    elseif page == "blacklist" and features.blacklist then
        return blacklist(player)
    elseif page == "mark" then
        local identifier, name = meant(options)
        if not identifier then
            return nil, "no_player"
        end
        local ok, why = Blacklist.add(player, identifier, name, options.reason)
        return ok and blacklist(player) or nil, why
    elseif page == "unmark" then
        local ok, why = Blacklist.remove(player, Records.person(options.who))
        return ok and blacklist(player) or nil, why
    end
    return nil, "not_now"
end

Medics.onChange(function(playerId, on)
    if not on then
        shut(playerId)
    end
    Board.changed()
end)

Down.on("down", function(playerId)
    shut(playerId)
end)

Blacklist.on(Board.changed)

function Board.start()
    if not features.dispatch then
        return
    end
    CreateThread(function()
        while true do
            Wait(settings.dispatch.every * 1000)
            push()
        end
    end)
end

return Board
