RewardClaims = {}

--@ Taking a reward. It is written down first, and the key of the table lets each one in once. Then it is handed out part by part, see
--@ shared/domain/claim.lua. What could not be handed out stays written down, and is tried again until it is with the player

local Claims, Claim, Rules, People, Hands, Book, Marks = RewardClaims, RewardClaim, RewardRules, RewardPeople, RewardHands, RewardBook, RavenMarks
local book <const> = People.book

local AGAIN <const> = RavenThings.whole(type(Config.Save) == "table" and Config.Save.again, 5, 3600) or 60
local KEEP <const> = RavenThings.whole(type(Config.Save) == "table" and Config.Save.keep, 100, 3650) or 200
local CLEAN_EVERY <const> = 43200
local ANSWER_MS <const> = 10000
local KINDS <const> = { [Book.TODAY] = "today", [Book.CALENDAR] = "calendar", [Book.STREAK] = "streak" }

local locks <const> = RavenLocks.new()
local wallet <const> = RavenWallet.new({ player = Config.FrameworkPlayerOf, save = Config.FrameworkSave, saved = Config.DatabaseMarks })
local last = 0
--@ Things the framework does not know, as kind and name
local unknown = {}

People.busy = locks.busy

local function copy(things)
    local out = {}
    for i, thing in ipairs(things) do
        out[i] = { kind = thing.kind, name = thing.name, count = thing.count, ammo = thing.ammo, days = thing.days, type = thing.type, garage = thing.garage }
    end
    return out
end

local function whatOf(entry, kind, slot, track, things)
    return {
        kind = KINDS[kind], minutes = kind == Book.TODAY and slot or nil, hours = entry and entry.hours, days = kind == Book.STREAK and slot or entry and entry.days,
        premium = track == Book.PREMIUM or entry ~= nil and entry.premium == true, things = copy(things),
    }
end

--@ The same for a reward that was left on its way, when the config may have changed since
local function described(row)
    local hours = row.kind == Book.CALENDAR and row.slot > Book.HOURS
    local entry = { hours = hours and row.slot - Book.HOURS or nil, days = row.kind == Book.CALENDAR and not hours and row.slot or nil }
    for _, one in ipairs(row.kind == Book.TODAY and book.today.list or {}) do
        entry.premium = entry.premium or one.slot == row.slot and one.premium
    end
    return whatOf(entry, row.kind, row.slot, row.track, row.things)
end

local function named(things)
    local out = {}
    for i, thing in ipairs(things) do
        out[i] = thing.count == 1 and thing.name or ("%d %s"):format(thing.count, thing.name)
    end
    return table.concat(out, ", ")
end

--@ Handing out

local gives = {}

--@ Everything for the bag with its mark, saved together
---@return boolean|nil done nil when it is with the player but nobody knows whether it was saved
---@return string|nil why
function gives.bag(row, part)
    local mark, player = Marks.given(row.id), Config.FrameworkPlayerOf(row.identifier)
    if not player then
        return false, "offline"
    end
    local marks = player.marks()
    if not Marks.has(marks, mark) then
        if Config.FrameworkLocked(player.source) then
            return false, "locked"
        end
        local why = player.fits(part.bag)
        if why then
            return false, why
        end
        player.mark(Marks.with(marks, mark))
        if not Hands.give(player, part.bag, "Reward") then
            player.mark(marks)
            return false, "failed"
        end
    end
    return wallet.saved(row.identifier, mark) or nil
end

function gives.vehicle(row, part)
    local thing = part.thing
    if not Config.GarageOn() then
        return false, "no_garage"
    end
    local done = Config.GarageNew(row.identifier, thing)
    if done then
        return true
    end
    --@ A no can be a lost answer, the plate knows
    local owner = Config.GarageOwner(thing.plate)
    if owner == row.identifier then
        return true
    elseif owner and done == false then
        --@ Somebody else got the plate first
        local plate = Config.GaragePlate()
        if plate then
            thing.plate = plate
            Config.DatabaseThings(row.id, row.things)
        end
    end
    if owner == nil or done == nil then
        return nil
    end
    return false, "no_garage"
end

local function readyFor(name)
    local action = type(Config.CustomActions) == "table" and Config.CustomActions[name]
    if type(action) ~= "table" or type(action.give) ~= "function" then
        return nil
    end
    if type(action.ready) == "function" then
        local ok, ready = pcall(action.ready)
        if not ok or not ready then
            return nil
        end
    end
    return action
end

--@ A script that stops never answers what it was asked before that
---@return boolean ok, any answer
local function asked(fn, ...)
    local args, waiting, over = table.pack(...), promise.new(), false
    local function finish(ok, answer)
        if not over then
            over = true
            waiting:resolve({ ok, answer })
        end
    end
    Citizen.CreateThreadNow(function()
        finish(pcall(fn, table.unpack(args, 1, args.n)))
    end)
    if not over then
        SetTimeout(ANSWER_MS, function()
            finish(false, "it did not answer")
        end)
    end
    local answer = Citizen.Await(waiting)
    return answer[1], answer[2]
end

--@ The other script is asked once. Only a clear no is a no
function gives.custom(row, part, number)
    local thing, player, action = part.thing, Config.FrameworkPlayerOf(row.identifier), readyFor(part.thing.name)
    if not player then
        return false, "offline"
    elseif not action then
        return false, "not_ready"
    end
    local function back()
        Config.DatabaseStep(row.id, Claim.ended(number - 1))
        row.step = Claim.ended(number - 1)
    end
    Config.DatabaseStep(row.id, Claim.began(number))
    row.step = Claim.began(number)
    --@ The database took its time, and the id can belong to another character by now
    player = Config.FrameworkPlayerOf(row.identifier)
    if not player then
        back()
        return false, "offline"
    end
    local ok, done = asked(action.give, player.source, thing.count, "Reward", ("raven_rewards:%d:%d"):format(row.id, part.at))
    if not ok then
        if action.again then
            return nil
        end
        Console.error("rewards", "giving %s of reward %d to %s failed, nobody knows whether they have it: %s", named({ thing }), row.id, row.identifier, tostring(done))
        return true
    elseif done == false then
        back()
        return false, "not_ready"
    end
    return true
end

--@ Goes on where a reward was left
---@return boolean done, string|nil why
local function proceed(entry, row)
    if not row.things then
        Console.error("rewards", "reward %d of %s can not be read, look at its row", row.id, row.owner)
        return false, "waits"
    end
    local parts = Claim.parts(row.things)
    while true do
        local number, unsure = Claim.next(row.step)
        local part = parts[number]
        if not part then
            break
        end
        local kind = part.bag and "bag" or part.thing.kind
        if unsure and not (kind == "custom" and (readyFor(part.thing.name) or {}).again) then
            Console.warning("rewards", "the server went down while %s got %s of reward %d. Nobody knows whether they have it, it is not given again", row.identifier, named({ part.thing }), row.id)
        else
            local done, why = (gives[kind] or function()
                return false, "failed"
            end)(row, part, number)
            if not done then
                return false, why or "waits"
            end
        end
        Config.DatabaseStep(row.id, Claim.ended(number))
        row.step = Claim.ended(number)
    end
    Config.DatabaseDone(row.id)
    wallet.unmark(row.identifier, Marks.given(row.id))
    entry.person.claims[row.key], entry.open[row.id] = Claim.DONE, nil
    return true
end

local function finish(entry, row, what)
    local ok, done, why = pcall(proceed, entry, row)
    if not ok then
        Console.error("rewards", "reward %d of %s stopped, it is tried again: %s", row.id, row.owner, tostring(done))
        return false, "waits"
    elseif not done then
        return false, why
    end
    local player = Config.FrameworkPlayerOf(row.identifier)
    local playerId = player and player.source
    what = what or described(row)
    Config.FrameworkLog("Reward taken", ("%s got %s"):format(player and player.name() or row.identifier, named(row.things)), playerId or row.identifier, {
        { name = "For", value = what.kind },
    }, { kind = what.kind, minutes = what.minutes, hours = what.hours, days = what.days, premium = what.premium, things = row.things, claim = row.id })
    if playerId then
        TriggerEvent("raven_rewards:claimed", playerId, what)
        RavenHooks.run("Claimed", playerId, what)
    end
    return true
end

---@return string|nil why
local function refuses(player, things)
    local bag = {}
    for _, thing in ipairs(things) do
        if thing.kind == "vehicle" then
            if not Config.GarageOn() then
                return "no_garage"
            end
        elseif thing.kind == "custom" then
            if not readyFor(thing.name) then
                return "not_ready"
            end
        elseif unknown[thing.kind .. ":" .. thing.name] then
            return "gone"
        else
            bag[#bag + 1] = thing
        end
    end
    return player.fits(bag)
end

--@ A reward that could not be handed out is taken out of the table again. Without an answer that can still happen later, so nothing of
--@ it is given until the table has said that it is gone
local function cancel(entry, row)
    local gone = pcall(Config.DatabaseCancel, row.id)
    if gone then
        entry.person.claims[row.key], entry.open[row.id] = nil, nil
    end
    entry.cancelled = entry.cancelled or {}
    entry.cancelled[row.id] = not gone or nil
    return gone
end

local function cancelAll(entry)
    for id in pairs(entry.cancelled or {}) do
        if entry.open[id] then
            cancel(entry, entry.open[id])
        else
            entry.cancelled[id] = nil
        end
    end
end

---@return boolean done, string|nil why
local function claim(playerId, kind, slot, track, owner)
    local entry, why = People.look(playerId)
    if not entry then
        return false, why
    elseif entry.owner ~= owner then
        return false, "offline"
    elseif not People.refresh(entry) then
        return false, "database"
    end
    cancelAll(entry)
    local player = Config.FrameworkPlayer(playerId)
    if not player or player.identifier ~= entry.identifier then
        return false, "offline"
    elseif not Config.UseWhileDead and RavenHooks.ask("IsDead", false, playerId) then
        return false, "dead"
    elseif Config.FrameworkLocked(playerId) then
        return false, "locked"
    end

    local reward, period, key = Rules.look(book, entry.person, book.clock.of(os.time()), kind, slot, track, People.premium(entry, player))
    if period == "had" and entry.person.claims[key] == Claim.BEGUN then
        for _, row in pairs(entry.open) do
            if row.key == key then
                if row.identifier ~= player.identifier then
                    return false, "other_character"
                elseif entry.cancelled and entry.cancelled[row.id] then
                    return false, "database"
                end
                return finish(entry, row)
            end
        end
    end
    if not reward then
        return false, period
    end
    why = refuses(player, reward.things)
    if why then
        return false, why
    end

    local things = copy(reward.things)
    local allowed
    allowed, why = RavenHooks.allow("WillClaim", playerId, whatOf(reward, kind, slot, track, things))
    if not allowed then
        return false, why or "refused"
    end
    for _, thing in ipairs(things) do
        if thing.kind == "vehicle" then
            thing.plate = Config.GaragePlate()
            if not thing.plate then
                return false, "no_garage"
            end
        end
    end
    --@ The days the reward was reached with are written before it is, so a crash in between can not count them again
    if not People.save() then
        return false, "database"
    end
    --@ The hook, the garage or the database took their time
    player = Config.FrameworkPlayer(playerId)
    if not player or player.identifier ~= entry.identifier or entry.playerId ~= playerId then
        return false, "offline"
    end
    why = refuses(player, things)
    if why then
        return false, why
    end

    last = Marks.stamp(last, os.time())
    local row = {
        id = last, owner = entry.owner, kind = kind, period = period, slot = slot, track = track, identifier = player.identifier, state = Claim.BEGUN, step = 0, things = things, key = key,
    }
    local ok, written = pcall(Config.DatabaseBegin, row)
    if not ok or not written then
        --@ It is there already, or may be. What the table says is read again before the next one
        entry.stale = true
        return false, ok and "had" or "database"
    end
    entry.person.claims[key], entry.open[row.id] = Claim.BEGUN, row

    local done
    done, why = finish(entry, row, whatOf(reward, kind, slot, track, things))
    if not done and row.step == 0 and why ~= "waits" then
        cancel(entry, row)
        return false, why
    end
    return done, not done and "waits" or nil
end

---@param kind integer RewardBook.TODAY, CALENDAR or STREAK
---@param slot integer minutes, a slot of the calendar or days in a row
---@param track integer
---@return boolean done, string|nil why
function Claims.claim(playerId, kind, slot, track)
    local entry = People.at(playerId)
    if not entry then
        return false, "offline"
    elseif not entry.person and not People.look(playerId) then
        return false, "not_ready"
    end
    return locks.run({ entry.owner }, claim, playerId, kind, slot, track, entry.owner)
end

--@ Hands out what somebody still gets, and takes away numbers that are over
local function again(entry)
    if not People.refresh(entry) then
        return
    end
    cancelAll(entry)
    local player = entry.playerId and Config.FrameworkPlayer(entry.playerId)
    if not player or player.identifier ~= entry.identifier then
        return
    end
    for _, mark in ipairs(player.marks()) do
        if not entry.open[-mark] then
            wallet.unmark(player.identifier, mark)
        end
    end
    local rows = {}
    for _, row in pairs(entry.open) do
        if row.identifier == player.identifier and not (entry.cancelled and entry.cancelled[row.id]) then
            rows[#rows + 1] = row
        end
    end
    table.sort(rows, function(a, b)
        return a.id < b.id
    end)
    for _, row in ipairs(rows) do
        local done, why = finish(entry, row)
        if done then
            Config.FrameworkNotify(player.source, "arrived", "success")
        elseif not entry.told and why ~= "offline" then
            entry.told = true
            Config.FrameworkNotify(player.source, why == "no_space" and "still_space" or "still_waits", "info")
        end
    end
end

---@param playerId integer
function Claims.join(playerId)
    local entry = People.look(playerId)
    if entry then
        entry.told = nil
        locks.run({ entry.owner }, again, entry)
    end
end

--@ Everybody with something open gets another try. Whoever takes a reward right now is left for the next time
function Claims.round()
    local list = {}
    for _, entry in pairs(People.all()) do
        if entry.person and (next(entry.open) or entry.stale) and not locks.busy(entry.owner) then
            list[#list + 1] = entry
        end
    end
    for _, entry in ipairs(list) do
        local ok, err = pcall(locks.run, { entry.owner }, again, entry)
        if not ok then
            Console.error("rewards", "what %s still gets could not be handed out: %s", entry.owner, tostring(err))
        end
    end
end

local function check()
    local bag = {}
    for _, one in ipairs(book.all()) do
        for _, thing in ipairs(one.entry.things) do
            if thing.kind == "item" or thing.kind == "weapon" or thing.kind == "account" then
                bag[#bag + 1] = thing
            elseif thing.kind == "custom" and not (type(Config.CustomActions) == "table" and Config.CustomActions[thing.name]) then
                Console.warning("config", "%s: Config.CustomActions does not say how to give %s, nobody can take it", one.what, thing.name)
            end
        end
    end
    unknown = {}
    for thing in pairs(Config.FrameworkUnknown(bag)) do
        local key = thing.kind .. ":" .. thing.name
        if not unknown[key] then
            unknown[key] = true
            Console.warning("config", "the framework does not know %s, nobody can take a reward with it", thing.name)
        end
    end
end

function Claims.start(highest)
    last = math.max(last, highest)
    Config.FrameworkOnItems(check)
    CreateThread(function()
        local cleaned = nil
        while true do
            Wait(AGAIN * 1000)
            Claims.round()
            if not cleaned or os.time() - cleaned >= CLEAN_EVERY then
                cleaned = os.time()
                local ok, err = pcall(Config.DatabaseClean, book.clock.of(cleaned) - KEEP)
                if not ok then
                    Console.error("database", "old rewards could not be cleaned up: %s", tostring(err))
                end
            end
        end
    end)
end

return Claims
