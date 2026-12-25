BattleBoards = {}

--@ Rankings, numbers of one person, and what a corrected result changes. Everything a player did is kept for the day, for the month and
--@ for ever, each with a number: 20261226, 20261200 and 0. So no question has to go through every day

local Boards = BattleBoards

Boards.PERIODS = { "day", "month", "season", "ever" }
Boards.PERIOD = { day = 1, month = 2, season = 3, ever = 4 }
Boards.SORTS = { "points", "kda", "kills", "rate", "revives", "mvps" }
Boards.SORT = { points = 1, kda = 2, kills = 3, rate = 4, revives = 5, mvps = 6 }
Boards.SCOPES = { "all", "gang", "own" }
Boards.SCOPE = { all = 1, gang = 2, own = 3 }
--@ What counts of a person in one round, in this order
Boards.AVERAGES = { "kills", "damage", "assists", "revives", "survived", "first" }

--@ The numbers a day is written under
---@param day integer 20261226
---@return integer[]
function Boards.written(day)
    return { day, day // 100 * 100, 0 }
end

--@ The numbers a period is read from
---@param period integer of Boards.PERIOD
---@param day integer today
---@param season integer months of a season, counted from January
---@return integer[] keys, integer since the first day of it, 0 is everything
function Boards.keys(period, day, season)
    local year, month = day // 10000, day // 100 % 100
    if period == Boards.PERIOD.day then
        return { day }, day
    elseif period == Boards.PERIOD.month then
        return { day // 100 * 100 }, year * 10000 + month * 100 + 1
    elseif period == Boards.PERIOD.season then
        local first, out = (month - 1) // season * season + 1, {}
        for one = first, month do
            out[#out + 1] = year * 10000 + one * 100
        end
        return out, year * 10000 + first * 100 + 1
    end
    return { 0 }, 0
end

local function pick(value, most, usual)
    value = math.tointeger(value)
    return value and value >= 1 and value <= most and value or usual
end

--@ What somebody asks for, with everything unknown replaced. mode and arena are nil for all of them
---@param raw any { period, mode, arena, sort }, sort is a place in Boards.SORTS or the name of a number other scripts add
---@param arenas integer how many there are
---@param known fun(name: string): boolean
---@return table { period, mode, arena, sort = name }
function Boards.read(raw, arenas, known)
    raw = type(raw) == "table" and raw or {}
    local sort = raw[4]
    if type(sort) ~= "string" or not known(sort) then
        sort = Boards.SORTS[math.tointeger(sort) or 0] or "points"
    end
    return { period = pick(raw[1], #Boards.PERIODS, Boards.PERIOD.month), mode = pick(raw[2], 3, nil), arena = pick(raw[3], arenas, nil), sort = sort }
end

--@ What somebody searches for: a code or the beginning of one, and a part of the name of a gang
---@return string|nil code, string|nil name nil when there is nothing to look for
function Boards.search(text)
    if type(text) ~= "string" or #text > 60 or not utf8.len(text) then
        return nil, nil
    end
    local name = text:gsub("%c", ""):match("^%s*(.-)%s*$")
    if name == "" then
        return nil, nil
    end
    local code = name:gsub("^#", ""):upper()
    return code:match("^%w+$") and #code <= 5 and code or nil, name:lower()
end

--@ Never died counts as once
---@return number
function Boards.kda(kills, assists, deaths)
    return math.floor((kills + assists) / math.max(1, deaths) * 100 + 0.5) / 100
end

--@ One round of somebody, or of everybody together
---@param sum table { rounds, kills, damage, assists, revives, deaths, first }
---@return number[] in the order of Boards.AVERAGES, survived and first are 0 to 1
function Boards.averages(sum)
    local rounds = math.max(1, sum.rounds)
    local function each(value)
        return math.floor(value / rounds * 100 + 0.5) / 100
    end
    return { each(sum.kills), math.floor(sum.damage / rounds + 0.5), each(sum.assists), each(sum.revives), sum.rounds > 0 and math.max(0, 1 - each(sum.deaths)) or 0, each(sum.first) }
end

--@ How often they won or lost in a row until now
---@param results integer[] newest first: 1 won, 2 lost, 0 a draw
---@return integer count, integer result
function Boards.streak(results)
    local first, count = results[1] or 0, 0
    for _, result in ipairs(results) do
        if result ~= first then
            break
        end
        count = count + 1
    end
    return first == 0 and 0 or count, first
end

--@ What winning, a draw and losing were worth, as it is kept with a match
---@param text string "3,1,0"
---@param usual table { win, draw, lose } for matches that do not know it
---@return integer[]
function Boards.worth(text, usual)
    local win, draw, lose = tostring(text):match("^(%d+),(%d+),(%d+)$")
    if not win then
        return { usual.win, usual.draw, usual.lose }
    end
    return { math.tointeger(tonumber(win)), math.tointeger(tonumber(draw)), math.tointeger(tonumber(lose)) }
end

--@ Whether a match can have ended like that
---@return boolean
function Boards.ended(a, b, need)
    return a >= 0 and b >= 0 and a <= need and b <= need and not (a == need and b == need)
end

local function winnerOf(a, b)
    return a > b and 1 or b > a and 2 or 0
end

--@ What changes when the result of a match is put right
---@param match table { scoreA, scoreB, winner, pointsA, pointsB, ranked, story, storyA, storyB, worth = { win, draw, lose } }
---@param a integer
---@param b integer the new score
---@param story integer|false 1 a point for the match, 2 a point for each round
---@return table|nil change { scoreA, scoreB, winner, pointsA, pointsB, storyA, storyB, moreA, moreB, storyMoreA, storyMoreB, wins = { a, b }, losses = { a, b } }, nil when it is the same
function Boards.amend(match, a, b, story)
    if a == match.scoreA and b == match.scoreB then
        return nil
    end
    local out = { scoreA = a, scoreB = b, winner = winnerOf(a, b), pointsA = match.pointsA, pointsB = match.pointsB, storyA = match.storyA, storyB = match.storyB }
    if match.ranked then
        local worth = match.worth
        out.pointsA = out.winner == 1 and worth[1] or out.winner == 0 and worth[2] or worth[3]
        out.pointsB = out.winner == 2 and worth[1] or out.winner == 0 and worth[2] or worth[3]
    end
    if match.story > 0 and story then
        if story == 1 then
            out.storyA, out.storyB = out.winner == 1 and 1 or 0, out.winner == 2 and 1 or 0
        else
            out.storyA, out.storyB = a, b
        end
    end
    out.moreA, out.moreB = out.pointsA - match.pointsA, out.pointsB - match.pointsB
    out.storyMoreA, out.storyMoreB = out.storyA - match.storyA, out.storyB - match.storyB
    out.wins, out.losses = {}, {}
    for side = 1, 2 do
        out.wins[side] = (out.winner == side and 1 or 0) - (match.winner == side and 1 or 0)
        out.losses[side] = (out.winner == 3 - side and 1 or 0) - (match.winner == 3 - side and 1 or 0)
    end
    return out
end

return Boards
