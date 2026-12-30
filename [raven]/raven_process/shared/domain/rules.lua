ProcessRules = {}

--@ What a round needs, how long it takes and what comes out of it. The server calls it with its own dice, the client only to show it

local Rules, Things = ProcessRules, RavenThings

Rules.DURATION_LEAST = 500
--@ All chances for one more together never get higher, so a won game stays a small thing
Rules.EXTRA_MOST = 50
Rules.STARS = 3

Rules.jobOk, Rules.open, Rules.fits = Things.jobOk, Things.open, Things.fits

--@ A whole number that came from a client, nil for everything else
function Rules.number(value, least, most)
    if type(value) ~= "number" then
        return nil
    end
    value = math.tointeger(value)
    return value and value >= least and value <= most and value or nil
end

--@ The same thing twice in a list becomes one entry
function Rules.merge(...)
    local out, at = {}, {}
    for _, list in ipairs({ ... }) do
        for i = 1, #list do
            local entry = list[i]
            local key = entry.kind .. ":" .. entry.name
            if entry.count > 0 then
                if at[key] then
                    at[key].count = at[key].count + entry.count
                else
                    at[key] = { kind = entry.kind, name = entry.name, count = entry.count }
                    out[#out + 1] = at[key]
                end
            end
        end
    end
    return out
end

function Rules.times(list, rounds)
    local out = {}
    for i = 1, #list do
        out[i] = { kind = list[i].kind, name = list[i].name, count = list[i].count * rounds }
    end
    return Rules.merge(out)
end

--@ How much fuel this many rounds burn
function Rules.fuel(fuel, rounds)
    if not fuel or rounds < 1 then
        return {}
    end
    return { { kind = fuel.kind, name = fuel.name, count = (rounds + fuel.every - 1) // fuel.every * fuel.count } }
end

--@ Everything rounds take, without the tools
function Rules.takes(recipe, rounds)
    return Rules.merge(Rules.times(recipe.takes, rounds), Rules.fuel(recipe.fuel, rounds))
end

---@param held fun(kind: string, name: string): integer
---@param worked boolean|nil the rounds are done already, so a tool that broke in the last one is not asked for again
---@return string|nil code "missing_tool" or "missing", string|nil name, integer|nil count what is still needed
function Rules.missing(recipe, rounds, held, worked)
    local takes = Rules.takes(recipe, rounds)
    local need = {}
    for i = 1, #takes do
        if takes[i].kind == "item" then
            need[takes[i].name] = takes[i].count
        end
    end
    for i = 1, #takes do
        local have = held(takes[i].kind, takes[i].name)
        if have < takes[i].count then
            return "missing", takes[i].name, takes[i].count - have
        end
    end
    for i = 1, worked and 0 or #recipe.tools do
        local name = recipe.tools[i].name
        if held("item", name) < (need[name] or 0) + 1 then
            return "missing_tool", name, 1
        end
    end
end

--@ What of a list is not in the bag
function Rules.lacking(list, held)
    local out = {}
    for i = 1, #list do
        if held(list[i].kind, list[i].name) < list[i].count then
            out[#out + 1] = list[i]
        end
    end
    return out
end

--@ How many rounds the player can pay for
function Rules.afford(recipe, held, most, worked)
    local low, high = 0, most
    while low < high do
        local middle = (low + high + 1) // 2
        if Rules.missing(recipe, middle, held, worked) then
            high = middle - 1
        else
            low = middle
        end
    end
    return low
end

function Rules.helpers(helpers, others)
    return helpers and others > 0 and math.min(helpers.most, helpers.faster * others) or 0
end

--@ faster and extra of a level, both in percent
function Rules.skill(skill, level)
    if not skill or not level then
        return 0, 0
    end
    return (skill.faster or 0) * level, (skill.extra or 0) * level
end

--@ The best of the things in the bag counts, not all of them together
---@return integer|nil index
function Rules.boost(recipe, held)
    local best
    for i = 1, #recipe.boosts do
        local boost = recipe.boosts[i]
        if held("item", boost.name) > 0 and (not best or boost.faster > recipe.boosts[best].faster) then
            best = i
        end
    end
    return best
end

function Rules.duration(base, faster, most)
    faster = math.max(0, math.min(most or 60, faster))
    return math.max(Rules.DURATION_LEAST, math.ceil(base * (100 - faster) / 100))
end

function Rules.extra(...)
    local sum = 0
    for _, value in ipairs({ ... }) do
        sum = sum + value
    end
    return math.max(0, math.min(Rules.EXTRA_MOST, sum))
end

--@ One entry of gives or bonus. It throws as often whether it hits or not, so the next entry always gets the same dice
local function throw(entry, dice)
    local hit, part = dice() < entry.chance, entry
    if entry.oneOf then
        local mark = dice() / 100 * entry.total
        part = entry.oneOf[#entry.oneOf]
        for i = 1, #entry.oneOf do
            mark = mark - entry.oneOf[i].weight
            if mark < 0 then
                part = entry.oneOf[i]
                break
            end
        end
    end
    local size = dice()
    if not hit or part.nothing then
        return nil
    end
    local count = part.least + math.floor(size / 100 * (part.most - part.least + 1))
    return count > 0 and { kind = part.kind, name = part.name, count = count } or nil
end

--@ What one round gives
---@param dice fun(): number 0 up to but not 100, a new one each time
---@param extra number chance for one more of the first thing that came out
---@return table main, table bonus what came on top, boolean lucky
function Rules.yield(recipe, dice, extra)
    local main, bonus = {}, {}
    for i = 1, #recipe.gives do
        main[#main + 1] = throw(recipe.gives[i], dice)
    end
    for i = 1, recipe.bonus and #recipe.bonus or 0 do
        bonus[#bonus + 1] = throw(recipe.bonus[i], dice)
    end
    local lucky = dice() < extra and main[1] ~= nil
    if lucky then
        bonus[#bonus + 1] = { kind = main[1].kind, name = main[1].name, count = 1 }
    end
    return Rules.merge(main), Rules.merge(bonus), lucky
end

--@ Several rounds together
function Rules.yields(recipe, rounds, dice, extra)
    local main, bonus, lucky = {}, {}, false
    for _ = 1, rounds do
        local a, b, luck = Rules.yield(recipe, dice, extra)
        main, bonus, lucky = Rules.merge(main, a), Rules.merge(bonus, b), lucky or luck
    end
    return main, bonus, lucky
end

--@ Whether so many rounds fit whatever the dice say. It is asked before they are thrown, a full bag never picks the result
---@return string|nil code, string|nil name
function Rules.safe(recipe, rounds, held, room)
    local most, heavy = {}, {}
    for _, list in ipairs({ recipe.gives, recipe.bonusFull == "stop" and recipe.bonus or {} }) do
        for i = 1, #list do
            local highest, heaviest, weight = {}, nil, -1
            for _, part in ipairs(list[i].oneOf or { list[i] }) do
                if part.name then
                    local key = part.kind .. ":" .. part.name
                    if not highest[key] then
                        highest[key] = { kind = part.kind, name = part.name, count = 0 }
                        most[#most + 1] = highest[key]
                    end
                    highest[key].count = math.max(highest[key].count, part.most)
                    local item = part.kind == "item" and room.item(part.name)
                    local own = (item and item.weight or 0) * part.most
                    if own > weight then
                        heaviest, weight = { kind = part.kind, name = part.name, count = part.most }, own
                    end
                end
            end
            heavy[#heavy + 1] = heaviest
        end
    end
    local own = Rules.takes(recipe, rounds)
    local code, name = Things.fits(own, Rules.times(most, rounds), held, { weight = 0, max = math.huge, item = room.item })
    if code then
        return code, name
    end
    return Things.fits(own, Rules.times(heavy, rounds), held, room)
end

--@ The most of these rounds that are safe
---@return integer rounds, string|nil why there are not more, string|nil name
function Rules.room(recipe, most, held, room)
    local why, name = Rules.safe(recipe, most, held, room)
    if not why then
        return most
    end
    local low, high = 0, most - 1
    while low < high do
        local middle = (low + high + 1) // 2
        if Rules.safe(recipe, middle, held, room) then
            high = middle - 1
        else
            low = middle
        end
    end
    return low, why, name
end

--@ Puts a bonus on top as far as there is room for it
---@return table gives, string|nil lost the first thing that did not fit as a whole
function Rules.top(own, gives, bonus, held, room)
    local lost
    for i = 1, #bonus do
        local entry = bonus[i]
        local low, high = 0, entry.count
        while low < high do
            local middle = (low + high + 1) // 2
            if Things.fits(own, Rules.merge(gives, { { kind = entry.kind, name = entry.name, count = middle } }), held, room) then
                high = middle - 1
            else
                low = middle
            end
        end
        if low > 0 then
            gives = Rules.merge(gives, { { kind = entry.kind, name = entry.name, count = low } })
        end
        lost = lost or low < entry.count and entry.name or nil
    end
    return gives, lost
end

--@ Which of these tools break in this round
function Rules.broken(tools, dice)
    local out = {}
    for i = 1, #tools do
        if tools[i].breaks and dice() < tools[i].breaks then
            out[#out + 1] = { kind = "item", name = tools[i].name, count = 1 }
        end
    end
    return out
end

--@ The dice of a furnace: the same row always throws the same numbers, so asking again changes nothing
function Rules.dice(seed, round)
    local state = seed * 1000003 + round * 7919
    return function()
        state = state + 0x9E3779B97F4A7C15
        local z = state
        z = (z ~ (z >> 30)) * 0xBF58476D1CE4E5B9
        z = (z ~ (z >> 27)) * 0x94D049BB133111EB
        z = z ~ (z >> 31)
        return (z >> 11) / (1 << 53) * 100
    end
end

--@ The most of these rounds that fit in the bag together, for goods that left the bag long ago
---@param yields table[] what each round gives
---@return integer rounds, table gives, string|nil why, string|nil name
function Rules.largest(yields, held, room)
    local best, gives, why, name = 0, {}, nil, nil
    local sum, at = {}, {}
    for i = 1, #yields do
        for _, entry in ipairs(yields[i]) do
            local key = entry.kind .. ":" .. entry.name
            if at[key] then
                at[key].count = at[key].count + entry.count
            else
                at[key] = { kind = entry.kind, name = entry.name, count = entry.count }
                sum[#sum + 1] = at[key]
            end
        end
        local code, what = Things.fits({}, sum, held, room)
        if not code then
            best, gives = i, Rules.merge(sum)
        elseif not why then
            why, name = code, what
        end
    end
    return best, gives, why, name
end

--@ Stars of a station: a won game is all of them. Without a game it is how soon the player came from the station before
---@param won boolean|nil nil without a game
---@param late integer ms since the station before was done
---@param quick integer ms that still count as quick
function Rules.stars(won, late, quick)
    if won ~= nil then
        return won and Rules.STARS or 1
    end
    if late <= quick then
        return Rules.STARS
    end
    return late <= quick * 2 and 2 or 1
end

--@ The part of the extra chance all stars together are worth
function Rules.starred(stars, extra)
    local sum = 0
    for i = 1, #stars do
        sum = sum + stars[i] - 1
    end
    return #stars > 0 and extra * sum / (#stars * (Rules.STARS - 1)) or 0
end

function Rules.total(things)
    local sum = 0
    for i = 1, #things do
        sum = sum + (things[i].kind == "item" and things[i].count or 0)
    end
    return sum
end

return Rules
