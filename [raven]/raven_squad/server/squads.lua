Squads = {}

--@ The squads that exist, who looks at them, and what each of those players is sent

local problems
Squads.book, problems = SquadBook.read(Config)

local STEP_MS <const> = 100
local IDLE_MS <const> = 500
local PROBLEM_MS <const> = 60000

local roster = SquadRoster.new()
Squads.roster = roster

--@ [name] = { squad, like, owner, names, renamed, viewers = { [playerId] = dimension | false }, changes, due }
local live = {}
local watching = 0
local lastNumber = #Squads.book.list
local complained = -PROBLEM_MS

--@ The arguments are packed once for all of them
local function send(event, players, ...)
    local payload = msgpack.pack_args(...)
    for i = 1, #players do
        TriggerClientEventInternal(event, players[i], payload, #payload)
    end
end

local function viewersOf(entry)
    local out = {}
    for playerId in pairs(entry.viewers) do
        out[#out + 1] = playerId
    end
    return out
end

local function open(squad, like, owner)
    live[squad.name] = {
        squad = squad, like = like, owner = owner, names = {}, renamed = {}, viewers = {}, due = 0,
        changes = SquadChanges.new({
            move = tonumber(Config.MinMove) or 0,
            turn = (squad.blip.heading or squad.dead.heading) and (tonumber(Config.MinTurn) or 0),
        }),
    }
end

for _, squad in ipairs(Squads.book.list) do
    open(squad)
end
for _, text in ipairs(problems) do
    Console.warning("squads", "%s", text)
end

function Squads.find(name)
    return live[name] and live[name].squad
end

function Squads.nameOf(playerId, person)
    local name = RavenHooks.ask("Name", nil, playerId, person)
    return type(name) == "string" and name or GetPlayerName(playerId) or tostring(playerId)
end

--@ The squads of the config and then the ones of scripts
function Squads.each(fn)
    for name, entry in pairs(live) do
        fn(name, entry.squad, entry.owner)
    end
end

function Squads.watch(name, playerId)
    local entry = live[name]
    if not entry or entry.viewers[playerId] ~= nil then
        return
    end
    entry.viewers[playerId] = false
    watching = watching + 1
    --@ A squad of the config is known to the client by its number
    local extra = entry.like and { entry.like.number, entry.squad.label, entry.squad.blip.color, entry.squad.name } or nil
    TriggerClientEvent("raven_squad:show", playerId, entry.squad.number, extra)
end

---@param quiet boolean? the player is gone, nothing to tell them
function Squads.unwatch(name, playerId, quiet)
    local entry = live[name]
    if not entry or entry.viewers[playerId] == nil then
        return
    end
    entry.viewers[playerId] = nil
    watching = watching - 1
    if not quiet then
        TriggerClientEvent("raven_squad:hide", playerId, entry.squad.number)
    end
end

--@ A member came, or has another name now. It goes out with the place, so a member who does not show has no name either
function Squads.name(name, playerId, text)
    local entry = live[name]
    if entry and entry.names[playerId] ~= text then
        entry.names[playerId] = text
        entry.renamed[playerId] = text and true or nil
    end
end

local function namesOf(entry, players)
    if not entry.squad.showName or #players == 0 then
        return nil
    end
    local out = {}
    for i = 1, #players do
        out[#out + 1] = players[i]
        out[#out + 1] = entry.names[players[i]] or tostring(players[i])
    end
    return out
end

---@return boolean made
function Squads.create(name, like, options, owner)
    if live[name] or not Squads.book.byName[like] then
        return false
    end
    lastNumber = lastNumber + 1
    local base = Squads.book.byName[like]
    open(SquadBook.like(base, name, lastNumber, options), base, owner)
    return true
end

function Squads.remove(name)
    local entry = live[name]
    if not entry then
        return
    end
    for _, playerId in ipairs(viewersOf(entry)) do
        Squads.unwatch(name, playerId)
    end
    roster.forget(name)
    live[name] = nil
end

--@ A player who is alone and looks at nobody but themself needs nothing
local function alone(entry, members)
    return not Config.ShowSelf and #members == 1 and entry.viewers[members[1]] ~= nil and next(entry.viewers, next(entry.viewers)) == nil
end

local function contains(list, value)
    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end
    return false
end

local function update(entry, now)
    local name = entry.squad.name
    local members = roster.players("member", name)
    local places = {}
    for _, playerId in ipairs(alone(entry, members) and {} or members) do
        local record, ped = Look.at(playerId, now)
        if record and (entry.squad.deadShown or not record.dead) and not RavenHooks.blocks("Hidden", playerId, ped, name) then
            local place = Look.dimension(playerId)
            places[place] = places[place] or {}
            places[place][playerId] = record
        end
    end

    local changed, news = entry.changes.next(places)
    for playerId in pairs(entry.renamed) do
        for place, records in pairs(places) do
            if records[playerId] then
                news[place] = news[place] or {}
                if not contains(news[place], playerId) then
                    table.insert(news[place], playerId)
                end
            end
        end
    end
    entry.renamed = {}
    local fresh, others = {}, {}
    for playerId, before in pairs(entry.viewers) do
        local place = Look.dimension(playerId)
        entry.viewers[playerId] = place
        --@ Someone who sees nobody yet does not need to hear that nobody is there
        if before or #entry.changes.players(place) > 0 then
            local list = before == place and others or fresh
            list[place] = list[place] or {}
            table.insert(list[place], playerId)
        end
    end
    for place, players in pairs(fresh) do
        send("raven_squad:move", players, entry.squad.number, entry.changes.all(place), true, namesOf(entry, entry.changes.players(place)))
    end
    for place, players in pairs(others) do
        local names = namesOf(entry, news[place] or {})
        if changed[place] or names then
            send("raven_squad:move", players, entry.squad.number, changed[place] or "", false, names)
        end
    end
end

CreateThread(function()
    while true do
        Wait(watching > 0 and STEP_MS or IDLE_MS)
        local now = GetGameTimer()
        --@ A copy, a hook can make or remove a squad on the way
        local entries = {}
        for _, entry in pairs(live) do
            entries[#entries + 1] = entry
        end
        for _, entry in ipairs(entries) do
            if live[entry.squad.name] == entry and now >= entry.due and next(entry.viewers) then
                entry.due = now + entry.squad.update
                local ok, err = pcall(update, entry, now)
                if not ok and now - complained >= PROBLEM_MS then
                    complained = now
                    Console.error("squads", "%s could not be sent: %s", entry.squad.name, tostring(err))
                end
            end
        end
    end
end)
