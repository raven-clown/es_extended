PoliceCases = {}

--@ The open cases: reported, taken, left and closed. What is over goes into the table, see server/history.lua for reading it

local Cases, Officers, People, Wire, Writer = PoliceCases, PoliceOfficers, PolicePeople, PoliceWire, PoliceWriter

local features <const>, settings <const> = Officers.book.features, Officers.book.settings
local rule <const> = settings.board
local pile <const> = PolicePile.new(rule, features.board and features.board.merge or false)
local CLEAN_EVERY <const> = 43200

local ready, ticking = false, false
--@ { ["kind identifier"] = os.time } of the last report, and { ["officer reporter"] = os.time } of the last one that counted
local reported, counted = {}, {}
--@ The cases that were closed last, the newest first
local latest = {}
local listeners = {}

---@param run fun(what: string, case: table) "added", "again", "taken", "left" or "closed"
function Cases.on(run)
    listeners[#listeners + 1] = run
end

local function tell(what, case)
    for _, run in ipairs(listeners) do
        run(what, case)
    end
end

function Cases.ready()
    return ready
end

function Cases.all()
    return pile.all()
end

function Cases.at(playerId)
    return pile.at(playerId)
end

function Cases.latest()
    return latest
end

--@ What other scripts get of a case
function Cases.public(case)
    local crew = {}
    for i, member in ipairs(case.crew) do
        crew[i] = {
            identifier = member.member or member.identifier, playerId = member.id, name = member.name, taken = member.taken, arrived = (member.arrived or 0) > 0 and member.arrived or nil, counts = member.counts,
        }
    end
    local kind = type(case.kind) == "number" and settings.kinds[case.kind].id or case.kind
    return {
        id = case.id, kind = kind, title = case.title ~= "" and case.title or nil, coords = vector3(case.x + 0.0, case.y + 0.0, (case.z or 0) + 0.0), at = case.at, count = case.count,
        taken = case.taken > 0 and case.taken or nil, ended = case.ended, result = case.result and Wire.ENDS[case.result] or nil, by = case.by ~= "" and case.by or nil,
        byName = case.byName ~= "" and case.byName or nil, note = case.note ~= "" and case.note or nil, crew = crew, paid = case.paid,
    }
end

--@ A new case for the cards, taken is the name of the first officer
function Cases.alert(case)
    return Wire.alert.pack({ id = case.id, n = case.n, kind = case.kind, title = case.title ~= "" and case.title or nil, x = case.x, y = case.y, z = case.z, taken = case.crew[1] and case.crew[1].name or nil })
end

local function toAll(name, ...)
    for playerId, who in pairs(Officers.all()) do
        if who.rights.board then
            TriggerClientEvent(name, playerId, ...)
        end
    end
end

--@ Whether the same person was here a moment ago. Remembers it when they were not
---@param list table<string, integer>
local function early(list, key, seconds)
    local now = os.time()
    if seconds <= 0 then
        return false
    elseif list[key] and now - list[key] < seconds then
        return true
    end
    list[key] = now
    return false
end

local function forgetOld()
    local now, most = os.time(), 0
    for _, kind in ipairs(settings.kinds) do
        most = math.max(most, kind.again)
    end
    for list, seconds in pairs({ [reported] = most, [counted] = rule.again * 60 }) do
        for key, at in pairs(list) do
            if now - at >= seconds then
                list[key] = nil
            end
        end
    end
end

---@param case table
---@param result integer of Wire.ENDS
local function close(case, result)
    if not pile.drop(case) then
        return false
    end
    local ended = os.time()
    local kind = settings.kinds[case.kind]
    local crew = PolicePile.crew(case, rule.results[result] == true, function(officer)
        return case.by == "" or not early(counted, officer .. " " .. case.by, rule.again * 60)
    end)
    local row = {
        id = case.id, kind = kind.id, title = case.title, x = case.x, y = case.y, z = case.z, at = case.at, taken = case.taken, ended = ended, result = result, count = case.count, by = case.by,
        byName = case.byName, note = case.note, about = "", paid = 0, crew = crew,
    }
    if rule.latest > 0 then
        table.insert(latest, 1, row)
        latest[rule.latest + 1] = nil
    end
    toAll("raven_police:over", case.id)
    Writer.push(function()
        Config.DatabaseCase(row)
    end, function()
        local public = Cases.public(row)
        TriggerEvent("raven_police:caseClosed", public)
        RavenHooks.run("CaseClosed", public)
    end)
    local names = {}
    for i, member in ipairs(crew) do
        names[i] = member.name
    end
    Config.FrameworkLog("Case closed", ("%s: %s (%s)"):format(case.title ~= "" and case.title or kind.label, Wire.ENDS[result], #names > 0 and table.concat(names, ", ") or "nobody went"),
        crew[1] and crew[1].member or nil, nil, { case = case.id })
    tell("closed", case)
    return true
end

--@ Only while there is an open case: whose time is over, and who arrived
local function tick()
    if ticking then
        return
    end
    ticking = true
    CreateThread(function()
        while next(pile.all()) do
            Wait(1000)
            local now = os.time()
            for _, case in ipairs(pile.over(now)) do
                for _, member in ipairs(case.crew) do
                    Config.FrameworkNotify(member.id, "case_late", "info")
                end
                close(case, #case.crew > 0 and Wire.END.late or Wire.END.expired)
            end
            for _, case in pairs(pile.all()) do
                for _, member in ipairs(case.crew) do
                    local ped = member.arrived == 0 and People.ped(member.id)
                    local at = ped and GetEntityCoords(ped)
                    if at and (at.x - case.rx) ^ 2 + (at.y - case.ry) ^ 2 <= rule.arrive ^ 2 then
                        member.arrived = now
                    end
                end
            end
        end
        ticking = false
    end)
end

--@ The requests of another resource this case is for
local function refer(case, ref)
    if ref then
        case.refs = case.refs or {}
        case.refs[ref] = true
    end
end

--@ Something was reported
---@param kindId string id in Config.Kinds
---@param coords any with x, y and z
---@param options table|nil { by = player id, name, phone, title, note, weapon, blur, bucket, ref }
---@return integer|false id, string|nil why
function Cases.add(kindId, coords, options)
    local kind = settings.kindOf[kindId]
    local x, y, z = nil, nil, nil
    if type(coords) == "table" or type(coords) == "vector3" or type(coords) == "vector4" then
        x, y, z = tonumber(coords.x), tonumber(coords.y), tonumber(coords.z)
    end
    options = type(options) == "table" and options or {}
    if not features.board then
        return false, "the feature board is off"
    elseif not ready then
        return false, "not ready"
    elseif not kind then
        return false, "there is no such kind in Config.Kinds"
    elseif not x or not y or x ~= x or y ~= y or math.abs(x) > 20000 or math.abs(y) > 20000 then
        return false, "coords is no place"
    end
    z = z and z == z and math.abs(z) <= 20000 and z or 0
    --@ Whoever is in a dimension of their own is in an event, nobody can go there
    if (tonumber(options.bucket) or 0) ~= 0 then
        return false, "not in the city"
    end
    local player = options.by and Config.FrameworkPlayer(math.tointeger(tonumber(options.by))) or nil
    if player and not options.ref and early(reported, kind.id .. " " .. player.identifier, kind.again) then
        return false, "reported a moment ago"
    end
    local now, same = os.time(), pile.same(kind.index, x, y, os.time())
    if same then
        refer(same, options.ref)
        pile.again(same, now)
        tell("again", same)
        return same.id
    elseif pile.full() then
        return false, "there are too many open cases"
    end
    local blur, turn = tonumber(options.blur) or kind.blur, math.random() * 2 * math.pi
    local far = math.max(0, math.min(1000, blur)) * math.sqrt(math.random())
    local case = pile.add({
        id = PoliceNumbers.next(), kind = kind.index, title = PoliceBook.line(options.title, 40), x = math.floor(x + far * math.cos(turn)), y = math.floor(y + far * math.sin(turn)), z = math.floor(z), rx = x, ry = y,
        by = player and player.identifier or "", byName = PoliceBook.line(options.name or player and player.name() or "", 60), phone = options.phone and PoliceBook.line(options.phone, 24) or nil,
        weapon = math.tointeger(options.weapon), note = PoliceBook.line(options.note, 100),
    }, now)
    refer(case, options.ref)
    toAll("raven_police:alert", Cases.alert(case))
    tick()
    tell("added", case)
    local public = Cases.public(case)
    TriggerEvent("raven_police:caseAdded", public)
    RavenHooks.run("CaseAdded", public)
    Config.FrameworkLog("Case opened", ("%s: %s"):format(kind.label, case.title ~= "" and case.title or case.byName), player and player.source or nil, nil, { case = case.id })
    return case.id
end

--@ Who got the card of a new case, nil when it was added to one that was open already
local function carded(case)
    if not case or case.count > 1 or not features.board.cards then
        return nil
    end
    local players = {}
    for playerId, who in pairs(Officers.all()) do
        if who.rights.board and who.rights.take then
            players[#players + 1] = playerId
        end
    end
    return { key = "case:" .. settings.kinds[case.kind].id, players = players }
end

--@ Somebody asks a service for help. The same ref again is the same case as long as it is open, without the pause between two reports
---@param service string the one of Config.Kinds
---@param request table { ref, playerId, name, phone, coords, bucket }, name nil for somebody who hides theirs
---@return integer|false id
---@return string|integer[]|nil why or the player ids of who goes there
---@return string[]|nil ends how it can be closed
---@return table|nil seen { key, players }, who got a card for it, only when the case is new
function Cases.serve(service, request)
    local ref = type(request) == "table" and request.ref or nil
    if type(ref) ~= "number" and type(ref) ~= "string" then
        return false, "there is no ref"
    end
    local found
    for _, case in pairs(pile.all()) do
        if case.refs and case.refs[ref] then
            found = case.id
        end
    end
    local why
    local fresh = not found
    if not found then
        for _, kind in ipairs(settings.kinds) do
            if kind.service and kind.service == service then
                found, why = Cases.add(kind.id, request.coords, { by = request.playerId, name = request.name or "", phone = request.phone, bucket = request.bucket, ref = ref })
                break
            end
        end
    end
    if not found then
        return false, why or "no kind in Config.Kinds is for this service"
    end
    local crew, ends = {}, {}
    for i, member in ipairs((pile.of(found) or { crew = {} }).crew) do
        crew[i] = member.id
    end
    for code = 1, Wire.CHOSEN do
        if rule.results[code] ~= nil then
            ends[#ends + 1] = Wire.ENDS[code]
        end
    end
    return found, crew, ends, fresh and carded(pile.of(found)) or nil
end

---@return boolean ok, string|nil why
function Cases.take(playerId, id)
    local case, player = pile.of(math.tointeger(id)), Officers.may(playerId, "take")
    if not player then
        return false, "no_right"
    end
    local why = pile.can(case, playerId)
    if why then
        return false, why
    end
    local ok, no = RavenHooks.allow("WillTake", playerId, Cases.public(case))
    if not ok then
        return false, no or "not_now"
    end
    --@ The hook may have waited
    player = Officers.may(playerId, "take")
    if not player then
        return false, "no_right"
    end
    why = pile.take(case, { id = playerId, identifier = player.identifier, name = PoliceBook.line(player.name(), 60) }, os.time())
    if why then
        return false, why
    end
    TriggerClientEvent("raven_police:mine", playerId, Cases.alert(case))
    if #case.crew == 1 then
        toAll("raven_police:taken", case.id, case.crew[1].name)
    end
    tell("taken", case)
    local public = Cases.public(case)
    TriggerEvent("raven_police:caseTaken", public, playerId)
    RavenHooks.run("CaseTaken", playerId, public)
    Config.FrameworkLog("Case taken", ("%s goes to %s"):format(player.name(), case.title ~= "" and case.title or settings.kinds[case.kind].label), playerId, nil, { case = case.id })
    return true
end

--@ An officer does not go there any more
---@return boolean ok, string|nil why
function Cases.leave(playerId)
    local case = pile.leave(playerId, os.time())
    if not case then
        return false, "case_gone"
    end
    --@ In this order their own game shows no new card for it
    toAll("raven_police:taken", case.id, case.crew[1] and case.crew[1].name or false)
    TriggerClientEvent("raven_police:mine", playerId, false)
    tell("left", case)
    TriggerEvent("raven_police:caseLeft", Cases.public(case), playerId)
    return true
end

--@ The officer who took it first says how it ended
---@return boolean ok, string|nil why
function Cases.finish(playerId, id, result)
    local case = pile.of(math.tointeger(id))
    result = math.tointeger(result)
    if not Officers.may(playerId, "take") then
        return false, "no_right"
    elseif not case then
        return false, "case_gone"
    elseif not case.crew[1] or case.crew[1].id ~= playerId then
        return false, "not_owner"
    elseif not result or rule.results[result] == nil then
        Config.FrameworkFlag(playerId, "closed a case in a way that does not exist")
        return false, "not_now"
    end
    return close(case, result), "case_gone"
end

--@ The same for a script, which only knows the names. One that can not be chosen here is no cheat then
---@return boolean ok, string|nil why
function Cases.finishAs(playerId, id, name)
    local result = Wire.END[name]
    if not result or rule.results[result] == nil then
        return false, "not_now"
    end
    local ok, why = Cases.finish(playerId, id, result)
    return ok, not ok and why or nil
end

--@ For scripts
---@param result string|nil of Wire.ENDS
---@return boolean closed
function Cases.close(id, result)
    local case = pile.of(math.tointeger(tonumber(id)))
    return case ~= nil and close(case, Wire.END[result] or Wire.END.script)
end

--@ Everything that is open, for an officer who came on duty or whose game asks again
function Cases.hello(playerId)
    local who = Officers.of(playerId)
    if not features.board or not who or not who.rights.board then
        return
    end
    local rows = {}
    for _, case in pairs(pile.all()) do
        rows[#rows + 1] = Cases.alert(case)
    end
    TriggerClientEvent("raven_police:open", playerId, rows)
end

Officers.onChange(function(playerId, who, before)
    if not (who and who.rights.take) and pile.at(playerId) then
        Cases.leave(playerId)
    end
    if who and who.rights.board and not (before and before.rights.board) then
        Cases.hello(playerId)
    end
end)

function Cases.start()
    if rule.latest > 0 and #latest == 0 then
        latest = Config.DatabaseHistory({ limit = rule.latest })
    end
    ready = true
    CreateThread(function()
        while true do
            local days, ok, more = settings.history.days, true, false
            while days > 0 do
                ok, more = pcall(Config.DatabaseClean, os.time() - math.floor(days * 86400))
                if not ok or not more then
                    break
                end
                Wait(1000)
            end
            if not ok then
                Console.warning("cases", "old cases could not be deleted: %s", tostring(more))
            end
            Wait(CLEAN_EVERY * 1000)
        end
    end)
    CreateThread(function()
        while true do
            Wait(600000)
            forgetOld()
        end
    end)
end

return Cases
