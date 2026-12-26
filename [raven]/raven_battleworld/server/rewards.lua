BattleRewards = {}

--@ Gives prizes. Each one is a row that is written with the result, and the player carries its number in the same row as their bag and
--@ their money. Whoever finds a prize that is not finished reads there whether it was given already, so a crash loses none and gives
--@ none twice

local Rewards, Book, Records, Prizes, Marks = BattleRewards, BattleBook, BattleRecords, BattlePrizes, RavenMarks

local rules <const> = Book.settings.prizes
local wallet <const> = RavenWallet.new({ player = Config.FrameworkPlayerOf, save = Config.FrameworkSave, saved = Config.DatabaseMarks })
--@ ms between two looks at what could not be given
local AGAIN <const> = 60000

--@ { [identifier] = true } of those who may still get something, of those it is looked at right now, and of those who know that they
--@ have no room. again is for whoever won something while it was looked at
local waiting, busy, told, again = {}, {}, {}, {}
--@ Whether anybody can have a prize at all
local active, looping = false, false

--@ A change of one thing in memory. What they have before and after counts, whatever the framework answers
---@return integer change
local function moved(player, thing, run, ...)
    local before = player.count(thing)
    local ok, err = pcall(run, thing, ...)
    if not ok then
        Console.error("prizes", "the framework could not change %s of %s: %s", thing.name, player.identifier, tostring(err))
    end
    return player.count(thing) - before
end

--@ All of it with its mark or nothing, and nothing in here waits
---@return boolean
local function hand(player, row, reason)
    local marks = player.marks()
    player.mark(Marks.with(marks, Marks.given(row.id)))
    for i, thing in ipairs(row.things) do
        local got = moved(player, thing, player.hand, thing.count, reason)
        if got ~= thing.count then
            for back = i, 1, -1 do
                local count = back == i and got or row.things[back].count
                if count > 0 and moved(player, row.things[back], player.unhand, count, reason) ~= -count then
                    Console.error("prizes", "%d %s could not be taken back from %s", count, row.things[back].name, player.identifier)
                end
            end
            player.mark(marks)
            return false
        end
    end
    return true
end

local function named(things)
    local out = {}
    for i, thing in ipairs(things) do
        out[i] = ("%d %s"):format(thing.count, thing.name)
    end
    return table.concat(out, ", ")
end

---@return boolean done
local function give(identifier, row)
    local player, mark = Config.FrameworkPlayerOf(identifier), Marks.given(row.id)
    if not player then
        return false
    end
    if not Marks.has(player.marks(), mark) then
        local why = player.fits(row.things)
        if not why and not hand(player, row, ("Battleworld %s"):format(row.code)) then
            why = "prize_failed"
        end
        if why then
            if not told[identifier] then
                told[identifier] = true
                Config.FrameworkNotify(player.source, why == "no_space" and "prize_space" or "prize_failed", "error")
                if why ~= "no_space" then
                    Console.warning("prizes", "%s can not get %s of the match %s, it is tried again", identifier, named(row.things), row.code)
                end
            end
            return false
        end
        told[identifier] = nil
        Config.FrameworkNotify(player.source, "prize", "success", row.code)
    end
    if not wallet.saved(identifier, mark) then
        return false
    end
    Config.DatabasePrizeGiven(row.id, os.time())
    wallet.unmark(identifier, mark)
    Config.FrameworkLog("Prize", ("%s: %s"):format(row.code, named(row.things)), identifier, { { name = "Code", value = row.code } }, { code = row.code })
    TriggerEvent("raven_battleworld:prized", identifier, row.code, row.things)
    RavenHooks.run("Prized", identifier, row.code, row.things)
    return true
end

--@ Everything one person still gets
---@return boolean done
local function settle(identifier)
    local rows = Config.DatabasePrizes(identifier)
    local player, owed = Config.FrameworkPlayerOf(identifier), {}
    if not player then
        return false
    end
    for _, row in ipairs(rows) do
        owed[Marks.given(row.id)] = true
    end
    --@ The table says that it was given, only taking the mark away came too late
    for _, mark in ipairs(player.marks()) do
        if not owed[mark] then
            wallet.unmark(identifier, mark)
        end
    end
    local done = true
    for _, row in ipairs(rows) do
        done = give(identifier, row) and done
    end
    return done
end

local look
function look(identifier)
    if busy[identifier] or not waiting[identifier] then
        return
    end
    busy[identifier], again[identifier] = true, nil
    local ok, done = Records.try("a prize could not be given", settle, identifier)
    busy[identifier] = nil
    if not Config.FrameworkPlayerOf(identifier) then
        --@ Whoever is gone is asked for again when they come back
        waiting[identifier], told[identifier], again[identifier] = nil, nil, nil
    elseif again[identifier] then
        look(identifier)
    elseif ok and done then
        waiting[identifier] = nil
    end
end

local function loop()
    if looping then
        return
    end
    looping = true
    CreateThread(function()
        while next(waiting) do
            Wait(AGAIN)
            local list = {}
            for identifier in pairs(waiting) do
                list[#list + 1] = identifier
            end
            for _, identifier in ipairs(list) do
                look(identifier)
            end
        end
        looping = false
    end)
end

---@param identifiers string[]
local function owe(identifiers)
    for _, identifier in ipairs(identifiers) do
        waiting[identifier], again[identifier] = true, busy[identifier]
        CreateThread(function()
            look(identifier)
        end)
    end
    if next(waiting) then
        loop()
    end
end

--@ The prizes of a match that is over. Runs before the result is written, and can wait
---@param match table for BattlePrizes.of
---@param people table[] { identifier, side, rounds }
---@param brief table for the hook
---@return table|nil { rows, most, since } for Config.DatabaseFinish
function Rewards.of(match, people, brief)
    local rows = rules and Prizes.of(rules, match, people) or {}
    if #rows == 0 then
        return nil
    end
    local all = {}
    for _, list in ipairs({ rules.winner, rules.mvp }) do
        for _, thing in ipairs(list) do
            all[#all + 1] = thing
        end
    end
    local unknown = {}
    for thing in pairs(Config.FrameworkUnknown(all)) do
        unknown[thing.kind .. thing.name] = true
    end
    local out = {}
    for _, row in ipairs(rows) do
        local things = {}
        for _, thing in ipairs(row.things) do
            things[#things + 1] = not unknown[thing.kind .. thing.name] and thing or nil
        end
        if #things > 0 and RavenHooks.allow("WillPrize", row.identifier, brief, things) then
            out[#out + 1] = { identifier = row.identifier, things = things }
        end
    end
    return #out > 0 and { rows = out, most = rules.each, since = Book.morning(os.time()) } or nil
end

--@ They are written down
---@param prizes table|nil from BattleRewards.of
function Rewards.written(prizes)
    local list = {}
    for i, row in ipairs(prizes and prizes.rows or {}) do
        list[i] = row.identifier
    end
    owe(list)
end

function Rewards.join(identifier)
    if active then
        told[identifier] = nil
        owe({ identifier })
    end
end

---@return table[] { code, things, made } of what somebody still gets
function Rewards.waits(identifier)
    local ok, rows = Records.try("the prizes could not be read", Config.DatabasePrizes, identifier)
    local out = {}
    for i, row in ipairs(ok and rows or {}) do
        out[i] = { code = row.code, things = row.things, made = row.made }
    end
    return out
end

--@ Prizes from before are given as well when the feature is off now
function Rewards.start()
    active = rules ~= false or Config.DatabasePrizesLeft()
    if not rules then
        return
    end
    Config.FrameworkOnItems(function()
        for _, list in ipairs({ rules.winner, rules.mvp }) do
            for thing in pairs(Config.FrameworkUnknown(list)) do
                Console.warning("config", "Config.Prizes: the framework does not know %s, nobody gets it", thing.name)
            end
        end
    end)
end

return Rewards
