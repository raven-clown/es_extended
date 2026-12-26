BattlePoints = {}

--@ Rank points and points of a story. A match says in its own row that they are still owed, and every payment has a number of its own, so
--@ a crash in the middle pays the rest later and nothing twice

local Points, Book, Records = BattlePoints, BattleBook, BattleRecords

local settings <const> = Book.settings
local AGAIN <const> = 30000
--@ ms something can still be written after nobody waits for the answer any more
local LATE <const> = 300000

--@ Matches that wait, and whether somebody is at it
local owed, paying = {}, false

---@param match table from Config.DatabaseOwed
---@return boolean done
local function pay(match)
    local ref, group = "battle:" .. match.code, settings.points.group
    local reason = ("Battleworld %s"):format(match.code)
    if match.ranked then
        for gang, amount in pairs({ [match.a] = match.pointsA, [match.b] = match.pointsB }) do
            if gang > 0 and amount > 0 and Config.Gang.points(gang, amount, group, reason, ref) == nil then
                return false
            end
        end
        if match.mode == BattleRules.MODE.citizens and match.pointsB > 0 then
            for _, person in ipairs(Config.DatabaseOwedPeople(match.id)) do
                if person.side == 2 and Config.Gang.citizenPoints(person.identifier, person.points, group, reason, ref) == nil then
                    return false
                end
            end
        end
    end
    if match.story > 0 and match.storyA + match.storyB > 0 then
        if Config.Gang.score(match.story, { [match.a] = match.storyA, [match.b] = match.storyB }, ref, "Battleworld") == nil then
            return false
        end
    end
    Config.DatabasePaid(match.id)
    return true
end

local function run()
    if paying then
        return
    end
    paying = true
    CreateThread(function()
        while #owed > 0 do
            local ok, done = Records.try("points could not be given", pay, owed[1])
            if ok and done then
                table.remove(owed, 1)
            else
                --@ Another match may work, this one goes to the end
                owed[#owed + 1] = table.remove(owed, 1)
                Wait(AGAIN)
            end
        end
        paying = false
    end)
end

---@param match table { id, code, mode, a, b, pointsA, pointsB, ranked, story, storyA, storyB }
function Points.owe(match)
    owed[#owed + 1] = match
    run()
end

--@ Matches of two gangs that count today. nil when there are not two, or when the database does not say it
---@return integer|nil
function Points.today(terms)
    if not terms.rank or terms.mode ~= BattleRules.MODE.gangs then
        return nil
    end
    local ok, count = Records.try("the matches of today could not be read", Config.DatabasePair, terms.a, terms.b, Book.morning(os.time()))
    return ok and count or nil
end

--@ What a match is worth
---@param match table { terms, sides, winner, walkover, played = { a, b } people of each side, score, today = Points.today when it started }
---@return table { ranked, a, b, story, storyA, storyB }
function Points.of(match)
    local terms, out = match.terms, { ranked = false, a = 0, b = 0, story = 0, storyA = 0, storyB = 0 }
    if match.walkover then
        return out
    end
    if terms.rank and math.min(match.played[1], match.played[2]) >= settings.points.least then
        --@ One question that fails does not cost a match its points
        local count = terms.mode ~= BattleRules.MODE.gangs and -1 or Points.today(terms) or match.today
        if count and count < settings.points.pair then
            out.ranked = true
            out.a = match.winner == 1 and terms.win or match.winner == 0 and terms.draw or terms.lose
            out.b = match.winner == 2 and terms.win or match.winner == 0 and terms.draw or terms.lose
        end
    end
    if terms.story and match.story then
        out.story = match.story.id
        if settings.story == 1 then
            out.storyA, out.storyB = match.winner == 1 and 1 or 0, match.winner == 2 and 1 or 0
        else
            out.storyA, out.storyB = match.score[1], match.score[2]
        end
    end
    return out
end

--@ What a corrected result gives or takes. A board has no numbers below 0, so taking can stop early. What somebody kept that way is
--@ remembered and counts when the result is corrected again
---@param fix table from Config.DatabaseFixes
---@return boolean done
local function settle(fix)
    local ref, group = ("battle:%s:fix:%d"):format(fix.code, fix.id), settings.points.group
    local reason = ("Battleworld %s, corrected"):format(fix.code)
    local over = Config.DatabaseOver(fix.match)
    local function change(run, who, key, amount)
        local wanted = amount - (over[key] or 0)
        if amount == 0 or wanted == 0 then
            over[key] = amount == 0 and over[key] or nil
            return true
        end
        local done, _, by = run(who, wanted, group, reason, ref)
        if done then
            over[key] = by ~= wanted and by - wanted or nil
        end
        return done
    end
    for gang, amount in pairs({ [fix.a] = fix.moreA, [fix.b] = fix.moreB }) do
        if gang > 0 and not change(Config.Gang.points, gang, "gang:" .. gang, amount) then
            return false
        end
    end
    if fix.mode == BattleRules.MODE.citizens and fix.moreB ~= 0 then
        for _, identifier in ipairs(Config.DatabaseSide(fix.match, 2)) do
            if not change(Config.Gang.citizenPoints, identifier, identifier, fix.moreB) then
                return false
            end
        end
    end
    if fix.story > 0 and (fix.storyMoreA ~= 0 or fix.storyMoreB ~= 0) then
        local done, why = Config.Gang.rescore(fix.story, { [fix.a] = fix.storyMoreA, [fix.b] = fix.storyMoreB }, ref, "Battleworld")
        if not done then
            return false
        elseif why then
            Console.warning("points", "match %s was corrected, but story %d keeps its points: %s", fix.code, fix.story, why)
        end
    end
    Config.DatabaseFixed(fix.id, over)
    return true
end

local mending, again, watch = false, false, 0

--@ Looks what corrected results still owe, and pays it. Nothing of it is kept in memory
---@param late boolean|nil nobody knows whether the last one was written, so it looks for a while
function Points.mend(late)
    again = true
    watch = late and GetGameTimer() + LATE or watch
    if mending then
        return
    end
    mending = true
    CreateThread(function()
        while again do
            again = false
            local ok, list = Records.try("corrected results could not be read", Config.DatabaseFixes)
            for _, fix in ipairs(ok and list or {}) do
                local fine, done = Records.try("a corrected result could not be paid", settle, fix)
                again = again or not fine or not done
            end
            again = again or not ok or #list == 100 or GetGameTimer() < watch
            if again then
                Wait(AGAIN)
            end
        end
        mending = false
    end)
end

function Points.start()
    Points.mend()
    local ok, list = Records.try("owed points could not be read", Config.DatabaseOwed)
    for _, match in ipairs(ok and list or {}) do
        owed[#owed + 1] = match
    end
    if #owed > 0 then
        run()
    end
end

return Points
