PoliceBoard = {}

--@ The window. Whoever has it open gets everything once and then only what changed, all of them the same message

local Board, Officers, People, Cases, History, Pages, Wire = PoliceBoard, PoliceOfficers, PolicePeople, PoliceCases, PoliceHistory, PolicePages, PoliceWire

local features <const>, settings <const> = Officers.book.features, Officers.book.settings

--@ { [playerId] = { key, and a boolean for each of Wire.FLAGS } } who has it open
local viewers = {}
--@ What they know: { cases = { [id] = { row, key } }, officers = { [playerId] = { row, key } }, moves = { [playerId] = { x, y, h } }, latest = id }
local known = nil
local queued, moving, telling = false, false, false

local function keyOf(row)
    local out = {}
    for i = 1, 15 do
        local value = row[i]
        out[i] = type(value) == "table" and table.concat(value, ",") or tostring(value)
    end
    return table.concat(out, "|")
end

local function look()
    local now = { cases = {}, officers = {}, moves = {} }
    if not features.board then
        return now
    end
    for id, case in pairs(Cases.all()) do
        local crew = {}
        for i, member in ipairs(case.crew) do
            crew[i] = member.id
        end
        local row = Wire.case.pack({
            id = id, n = case.n, kind = case.kind, title = case.title ~= "" and case.title or nil, x = case.x, y = case.y, at = case.at, till = case.till, count = case.count,
            by = case.byName ~= "" and case.byName or nil, phone = case.phone, weapon = case.weapon, note = case.note ~= "" and case.note or nil, crew = crew,
            call = case.refs and true or nil,
        })
        now.cases[id] = { row = row, key = keyOf(row) }
    end
    for playerId, who in pairs(Officers.all()) do
        if who.rights.take then
            local case = Cases.at(playerId)
            local row = Wire.officer.pack({ id = playerId, name = who.name, case = case and case.id or nil })
            now.officers[playerId] = { row = row, key = keyOf(row) }
            local ped = features.board.officers and People.ped(playerId)
            if ped then
                local at = GetEntityCoords(ped)
                now.moves[playerId] = { math.floor(at.x), math.floor(at.y), math.floor(GetEntityHeading(ped)) }
            end
        end
    end
    local latest = Cases.latest()[1]
    now.latest = features.board.latest and latest and latest.id or nil
    return now
end

local function latest()
    local out = {}
    if features.board.latest then
        for i, row in ipairs(Cases.latest()) do
            out[i] = History.pack(row)
        end
    end
    return out
end

local function changes(before, after)
    local rows, over = {}, {}
    for id, entry in pairs(after) do
        if not before[id] or before[id].key ~= entry.key then
            rows[#rows + 1] = entry.row
        end
    end
    for id in pairs(before) do
        if not after[id] then
            over[#over + 1] = id
        end
    end
    return #rows > 0 and rows or nil, #over > 0 and over or nil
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
    local before = known or { cases = {}, officers = {}, moves = {} }
    known = now
    local message = {}
    message.cases, message.over = changes(before.cases, now.cases)
    message.officers, message.left = changes(before.officers, now.officers)
    message.moves = moved(before.moves, now.moves)
    message.latest = now.latest ~= before.latest and latest() or nil
    if next(message) == nil then
        return
    end
    message.now = os.time()
    for playerId, viewer in pairs(viewers) do
        if viewer.board then
            TriggerClientEvent("raven_police:board", playerId, message)
        end
    end
end

--@ Something happened. Everything of the same moment goes out together
local function changed()
    if queued or not next(viewers) then
        return
    end
    queued = true
    SetTimeout(50, function()
        queued = false
        push()
    end)
end

local function shut(playerId)
    if viewers[playerId] then
        viewers[playerId] = nil
        TriggerClientEvent("raven_police:board", playerId, false)
    end
end

--@ Only while somebody has it open
local function move()
    if moving then
        return
    end
    moving = true
    CreateThread(function()
        while next(viewers) do
            Wait(settings.board.every * 1000)
            local list = {}
            for playerId in pairs(viewers) do
                list[#list + 1] = playerId
            end
            for _, playerId in ipairs(list) do
                if RavenHooks.blocks("IsDead", playerId) then
                    shut(playerId)
                end
            end
            push()
        end
        known, moving = nil, false
    end)
end

---@param flags boolean[] of Wire.FLAGS
---@return table viewer
local function viewerOf(flags)
    local viewer = { key = keyOf(flags) }
    for i, name in ipairs(Wire.FLAGS) do
        viewer[name] = flags[i]
    end
    return viewer
end

---@param flags boolean[]
---@return boolean
local function open(playerId, flags)
    push()
    viewers[playerId] = viewerOf(flags)
    known = known or look()
    local sees = viewers[playerId].board
    local all = { cases = {}, officers = {}, moves = {}, latest = sees and latest() or {}, now = os.time(), full = true }
    for _, entry in pairs(sees and known.cases or {}) do
        all.cases[#all.cases + 1] = entry.row
    end
    for id, entry in pairs(sees and known.officers or {}) do
        all.officers[#all.officers + 1] = entry.row
        local at = known.moves[id]
        for _, value in ipairs(at and { id, at[1], at[2], at[3] } or {}) do
            all.moves[#all.moves + 1] = value
        end
    end
    --@ Who looks, and what they see and may do
    all.me = { playerId, table.unpack(flags) }
    TriggerClientEvent("raven_police:board", playerId, all)
    move()
    return true
end

function Board.close(playerId)
    viewers[playerId] = nil
end

--@ Whether their job could see any of it
local function could(playerId)
    for _, right in ipairs({ "board", "charge", "records", "release" }) do
        if Officers.could(playerId, right) then
            return true
        end
    end
    return false
end

--@ Everything an officer does in the window and with the cards
---@return boolean ok, string|nil why
function Board.run(playerId, code, id, result)
    local op = Wire.OPS[math.tointeger(code) or 0]
    if not op then
        Config.FrameworkFlag(playerId, "pressed something on the board that does not exist")
        return false, "not_now"
    elseif op == "close" then
        Board.close(playerId)
        return true
    end
    local flags = Pages.flags(Officers.of(playerId))
    if op ~= "open" and not features.board then
        return false, "not_now"
    elseif not flags or op ~= "open" and not Officers.may(playerId, "board") then
        if not could(playerId) then
            Config.FrameworkFlag(playerId, "asked for the window of the police without a job that has it")
        end
        return false, "no_right"
    elseif RavenHooks.blocks("IsDead", playerId) then
        return false, "you_dead"
    elseif PoliceCuffs.is(playerId) then
        return false, "you_in_cuffs"
    elseif PoliceJail.is(playerId) then
        return false, "you_in_jail"
    elseif op == "open" then
        return open(playerId, flags)
    elseif op == "take" then
        return Cases.take(playerId, id)
    elseif op == "leave" then
        return Cases.leave(playerId)
    end
    return Cases.finish(playerId, id, result)
end

Officers.onChange(function(playerId, who)
    local viewer, flags = viewers[playerId], Pages.flags(who)
    if viewer and not flags then
        shut(playerId)
    elseif viewer and viewer.key ~= keyOf(flags) then
        open(playerId, flags)
    end
    changed()
end)

Cases.on(changed)

--@ The page of the prisoners asks again. A minute with many of them is one message
PoliceJail.on(function()
    if telling or not next(viewers) then
        return
    end
    telling = true
    SetTimeout(500, function()
        telling = false
        for playerId, viewer in pairs(viewers) do
            if viewer.prisoners then
                TriggerClientEvent("raven_police:board", playerId, { jail = true, now = os.time() })
            end
        end
    end)
end)

--@ Somebody in handcuffs or in jail looks at nothing
AddEventHandler("raven_police:cuffed", function(playerId, on)
    if on then
        shut(playerId)
    end
end)

AddEventHandler("raven_police:jailed", function(_, playerId)
    if playerId then
        shut(playerId)
    end
end)

return Board
