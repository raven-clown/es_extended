RewardPeople = {}

--@ Who is here and how long. Nothing counts seconds: the time is worked out from when somebody came whenever it is asked for, when they
--@ leave, and now and then for everybody at once

local People, Rules = RewardPeople, RewardRules

local book <const> = RewardBook.new(Config, function(what, text)
    Console.warning("config", "%s: %s", what, text)
end)
People.book = book

local save <const> = type(Config.Save) == "table" and Config.Save or {}
local EVERY <const> = RavenThings.whole(save.every, 10, 3600) or 300
--@ How many rows go out in one command
local ROWS <const> = 200
--@ Days before today that are read. Somebody can have come on one of them
local BACK <const> = 8
local LOOK_EVERY <const> = 10000

--@ { [owner] = entry } and { [playerId] = entry }. entry = { owner, identifier, playerId, name, person, from, pending, open, days, streak,
--@ still }. from is the ms from which on the time is not counted yet, pending is time from before the rows were read, open are the
--@ rewards that are not handed out completely, days and streak say what is not written down yet. person is nil until the rows were read
local people, byPlayer = {}, {}
local dirty = {}
local ready = false
local locks <const> = RavenLocks.new()

local function markDirty(entry, days, streak)
    for day in pairs(days or {}) do
        entry.days[day] = true
    end
    entry.streak = entry.streak or streak
    if next(entry.days) or entry.streak then
        dirty[entry.owner] = entry
    end
end

local function add(entry, now, seconds)
    markDirty(entry, Rules.add(book, entry.person, now, seconds))
end

--@ Brings the time of somebody up to now
---@param stop integer|nil ms up to which it counts, now when left out
local function settle(entry, stop)
    local now, seconds = GetGameTimer(), 0
    if entry.from then
        local till = stop and math.min(stop, now) or now
        seconds = math.max(0, till - entry.from) // 1000
        --@ The clock of the game begins again after some weeks
        entry.from = now < entry.from and now or entry.from + seconds * 1000
    end
    if not entry.person then
        if seconds > 0 then
            entry.pending[#entry.pending + 1] = { os.time(), seconds }
        end
        return
    end
    for _, part in ipairs(entry.pending) do
        add(entry, part[1], part[2])
    end
    entry.pending = {}
    --@ Nobody who left is here on a new day
    if entry.playerId or seconds > 0 then
        add(entry, os.time(), seconds)
    end
end

local function takeClaims(entry, rows)
    local claims, open = {}, {}
    for _, row in ipairs(rows) do
        local key = Rules.key(row.kind, row.period, row.slot, row.track)
        claims[key] = row.state
        if row.state == RewardClaim.BEGUN then
            row.owner, row.key = entry.owner, key
            open[row.id] = row
        end
    end
    entry.person.claims, entry.open, entry.stale = claims, open, nil
end

local function firstOf(person)
    return math.min((book.clock.roundOf(book.clock.of(os.time()) - BACK)), person.streak.count > 0 and person.streak.start or math.maxinteger)
end

--@ Reads what is known of somebody. Whoever comes in between waits for the same answer
---@return boolean read
local function load(entry)
    if not ready then
        return false
    end
    return locks.run({ entry.owner }, function()
        if entry.person then
            return true
        end
        local ok, err = pcall(function()
            local row = Config.DatabasePerson(entry.owner) or { start = 0, last = -1, count = 0, premium = 0 }
            local person = { streak = { start = row.start, last = row.last, count = row.count }, premium = entry.premium or row.premium, claims = {} }
            local from = firstOf(person)
            person.days = Config.DatabaseDays(entry.owner, math.min(from, book.clock.of(os.time()) - BACK))
            local claims = Config.DatabaseClaims(entry.owner, from)
            entry.person = person
            takeClaims(entry, claims)
        end)
        if not ok then
            Console.error("database", "the rewards of %s could not be read, it is tried again: %s", entry.owner, tostring(err))
        end
        return ok
    end)
end

--@ Reads the rewards again after an answer of the database got lost. Only for whoever holds the lock of RewardClaims, otherwise one that is
--@ being handed out could come back as it was before
---@return boolean read
function People.refresh(entry)
    if not entry.stale then
        return true
    end
    local ok, rows = pcall(Config.DatabaseClaims, entry.owner, firstOf(entry.person))
    if ok then
        takeClaims(entry, rows)
    end
    return ok
end

--@ Writing. Everybody who waits while one round is written shares the next one, so a hundred at once are still one command

local running, nextRound = false, nil
--@ Whose rows are being written right now
local writing = {}

---@return table[] list, table[] commands { { run, rows }, ... }
local function collect()
    local list, days, streaks, commands = {}, {}, {}, {}
    for owner, entry in pairs(dirty) do
        list[#list + 1] = { entry = entry, days = entry.days, streak = entry.streak }
        for day in pairs(entry.days) do
            days[#days + 1] = { owner, day, entry.person.days[day] }
        end
        if entry.streak then
            streaks[#streaks + 1] = { owner, entry.person.streak.start, entry.person.streak.last, entry.person.streak.count }
        end
        entry.days, entry.streak = {}, nil
    end
    dirty = {}
    for _, part in ipairs({ { Config.DatabaseSaveDays, days }, { Config.DatabaseSavePeople, streaks } }) do
        for i = 1, #part[2], ROWS do
            commands[#commands + 1] = { part[1], table.move(part[2], i, math.min(i + ROWS - 1, #part[2]), 1, {}) }
        end
    end
    return list, commands
end

local function again(list)
    for _, was in ipairs(list) do
        markDirty(was.entry, was.days, was.streak)
    end
end

---@return boolean written
local function write()
    local list, commands = collect()
    writing = list
    local ok, err = pcall(function()
        for _, command in ipairs(commands) do
            command[1](command[2])
        end
    end)
    writing = {}
    if not ok then
        again(list)
        Console.error("database", "the time of %d people could not be written, it is tried again: %s", #list, tostring(err))
    end
    return ok
end

--@ claims.lua says here whether a reward of somebody is being handed out
function People.busy()
    return false
end

--@ Whoever left stays in memory until everything of them is written
local function forget()
    for owner, entry in pairs(people) do
        if not entry.playerId and not dirty[owner] and #entry.pending == 0 and not locks.busy(owner) and not People.busy(owner) then
            people[owner] = nil
        end
    end
end

--@ Writes everything that is not written yet, and waits for it
---@return boolean written
function People.save()
    if not next(dirty) and not running then
        return true
    end
    if not nextRound then
        local round = promise.new()
        nextRound = round
        CreateThread(function()
            while running do
                Wait(0)
            end
            running, nextRound = true, nil
            local ok, done = pcall(write)
            running = false
            round:resolve(ok and done)
        end)
    end
    return Citizen.Await(nextRound)
end

--@ The person as they are now, with the time up to this moment
---@return table|nil entry, string|nil why
function People.look(playerId)
    local entry = byPlayer[playerId]
    if not entry then
        return nil, "offline"
    elseif not entry.person and not load(entry) then
        return nil, "not_ready"
    elseif byPlayer[playerId] ~= entry then
        return nil, "offline"
    end
    settle(entry)
    return entry
end

---@return table|nil entry Also when nothing of them was read yet
function People.at(playerId)
    return byPlayer[playerId]
end

---@param player table of Config.FrameworkPlayer
---@return table entry
function People.join(player)
    local owner, before = player.owner, byPlayer[player.source]
    if before and before.owner == owner and before.identifier == player.identifier then
        return before
    elseif before then
        People.leave(player.source)
    end
    local entry = people[owner]
    if not entry then
        entry = { owner = owner, pending = {}, days = {}, open = {} }
        people[owner] = entry
    elseif entry.playerId then
        settle(entry)
        byPlayer[entry.playerId] = nil
    end
    entry.identifier, entry.playerId, entry.from, entry.still = player.identifier, player.source, GetGameTimer(), nil
    byPlayer[player.source] = entry
    return entry
end

function People.leave(playerId)
    local entry = byPlayer[playerId]
    if not entry then
        return
    end
    byPlayer[playerId] = nil
    settle(entry)
    entry.playerId, entry.from, entry.still = nil, nil, nil
end

--@ Whoever has premium now. player is of Config.FrameworkPlayer
---@return boolean
function People.premium(entry, player)
    return book.premium and ((entry.person.premium or 0) > os.time() or Config.FrameworkPremium(player) or RavenHooks.ask("Premium", false, player.source) == true)
end

--@ One change of the premium of somebody after the other, so two gifts at once are both there
---@param who integer|string
---@return boolean done
function People.locked(who, fn)
    local entry = byPlayer[who] or people[who]
    local owner = entry and entry.owner or type(who) == "string" and who ~= "" and who or nil
    if not owner or not ready or entry and entry.playerId and not entry.person and not load(entry) then
        return false
    end
    return locks.run({ "premium:" .. owner }, fn)
end

---@param who integer|string A player id, or the owner as the table has it
---@param till integer Seconds since 1970, 0 takes it away
---@return boolean done
function People.setPremium(who, till)
    local entry = byPlayer[who] or people[who]
    local owner = entry and entry.owner or type(who) == "string" and who ~= "" and who or nil
    if not owner or not ready then
        return false
    end
    local ok, err = pcall(Config.DatabasePremium, owner, till)
    if not ok then
        Console.error("database", "the premium of %s could not be written: %s", owner, tostring(err))
        return false
    end
    entry = people[owner]
    if entry and entry.person then
        entry.person.premium = till
    elseif entry then
        --@ Their rows are read right now, and may be older than this
        entry.premium = till
    end
    return true
end

---@param who integer|string
---@return integer|nil till 0 without one that was given, nil when nobody can say it now
function People.premiumTill(who)
    local entry = byPlayer[who] or people[who]
    if entry and entry.person then
        return entry.person.premium
    elseif type(who) ~= "string" or not ready then
        return nil
    end
    local ok, row = pcall(Config.DatabasePerson, who)
    if not ok then
        Console.error("database", "the premium of %s could not be read, nothing was changed: %s", who, tostring(row))
        return nil
    end
    return row and row.premium or 0
end

--@ A command passes the id of a player as text
---@param who any
---@return integer|string|nil a player id, or an owner as the table has it
function People.named(who)
    if type(who) == "string" and #who <= 6 then
        return math.tointeger(tonumber(who)) or who ~= "" and who or nil
    end
    return type(who) == "string" and who or math.tointeger(tonumber(who))
end

--@ { [playerId] = entry } of everybody who is here
function People.all()
    return byPlayer
end

--@ Standing still. One look at everybody, and only when the feature is on
local function rest(idle)
    local after = idle.minutes * 60000
    while true do
        Wait(LOOK_EVERY)
        local now = GetGameTimer()
        for playerId, entry in pairs(byPlayer) do
            local ped = GetPlayerPed(playerId)
            if ped and ped ~= 0 then
                local at, still = GetEntityCoords(ped), entry.still
                if not still or #(at - still.at) > idle.meters then
                    entry.still = { at = at, since = now }
                    entry.from = entry.from or now
                elseif entry.from and now - still.since >= after then
                    settle(entry, still.since + after)
                    entry.from = nil
                end
            end
        end
    end
end

--@ Writes what is new. With everybody = true the time of all who are here is brought up to now first
---@param everybody boolean|nil
function People.round(everybody)
    local unread = {}
    for _, entry in pairs(people) do
        if not entry.person then
            unread[#unread + 1] = entry
        elseif everybody then
            settle(entry)
        end
    end
    for _, entry in ipairs(unread) do
        if load(entry) then
            settle(entry)
        end
    end
    People.save()
    forget()
end

function People.start()
    ready = true
    if book.features.idle then
        CreateThread(function()
            rest(book.features.idle)
        end)
    end
    CreateThread(function()
        while true do
            Wait(EVERY * 1000)
            People.round(true)
        end
    end)
end

--@ Somebody left. Many who leave at once are written together
local soon = false
function People.later()
    if soon then
        return
    end
    soon = true
    SetTimeout(1000, function()
        soon = false
        People.round()
    end)
end

--@ The resource stops. Nothing goes on after a wait any more, so every command is sent at once, also what a round was still writing
function People.stop()
    for _, entry in pairs(people) do
        settle(entry)
    end
    again(writing)
    local _, commands = collect()
    for _, command in ipairs(commands) do
        Citizen.CreateThreadNow(function()
            local ok, err = pcall(command[1], command[2])
            if not ok then
                Console.error("database", "the time of up to %d people could not be written before the stop: %s", #command[2], tostring(err))
            end
        end)
    end
end

return People
