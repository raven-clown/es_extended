ProcessFurnace = {}

--@ A furnace is a row with the second it was filled in. Nothing runs while it burns, everything is worked out when somebody looks

local Furnace, Rules, Marks = ProcessFurnace, ProcessRules, RavenMarks

--@ BEGUN  the raw goods may or may not have left the bag yet
--@ OWED   somebody takes something out right now
--@ BURNS  filled, what is ready follows from the time
Furnace.BEGUN, Furnace.OWED, Furnace.BURNS = Marks.BEGUN, Marks.OWED, 5

--@ The last round that is ready, counted from the first one
function Furnace.ready(row, now)
    return math.min(row.rounds, math.max(0, (now - row.since) * 1000) // row.duration)
end

--@ What a round gives. It was settled the moment the furnace was filled
function Furnace.yield(recipe, row, round)
    return (Rules.yield(recipe, Rules.dice(row.seed, round), row.extra))
end

--@ What went in, as it is kept in the row: { { kind, name, count of one round }, ... } and { name, count, every }
function Furnace.uses(recipe)
    local out = { takes = {} }
    for i, entry in ipairs(Rules.merge(recipe.takes)) do
        out.takes[i] = { entry.kind, entry.name, entry.count }
    end
    if recipe.fuel then
        out.fuel = { recipe.fuel.name, recipe.fuel.count, recipe.fuel.every }
    end
    return out
end

--@ What goes back when the furnace is stopped after so many rounds. Fuel that burns already is gone
function Furnace.rest(uses, rounds, ready)
    local left = rounds - ready
    if left < 1 then
        return {}
    end
    local out = {}
    for _, entry in ipairs(uses.takes or {}) do
        out[#out + 1] = { kind = entry[1], name = entry[2], count = entry[3] * left }
    end
    if uses.fuel then
        local fuel = { kind = "item", name = uses.fuel[1], count = uses.fuel[2], every = uses.fuel[3] }
        local all, burnt = Rules.fuel(fuel, rounds)[1].count, Rules.fuel(fuel, ready + 1)[1].count
        out[#out + 1] = { kind = "item", name = fuel.name, count = all - burnt }
    end
    return Rules.merge(out)
end

--@ Everything that went in, for a furnace whose recipe is not in the config any more
function Furnace.whole(uses, rounds)
    local fuel = uses.fuel and Rules.fuel({ kind = "item", name = uses.fuel[1], count = uses.fuel[2], every = uses.fuel[3] }, rounds) or {}
    local takes = {}
    for i, entry in ipairs(uses.takes or {}) do
        takes[i] = { kind = entry[1], name = entry[2], count = entry[3] * rounds }
    end
    return Rules.merge(takes, fuel)
end

--@ What to do with a row nobody finished
---@param marks integer[] what the owner carries
---@return string "burn" the goods left the bag, "drop" they never did, "close" the owner has it, "back" they got nothing, "fine"
function Furnace.next(row, marks)
    if row.state == Furnace.BEGUN then
        return Marks.has(marks, row.id) and "burn" or "drop"
    elseif row.state == Furnace.OWED then
        return Marks.has(marks, Marks.given(row.turn)) and "close" or "back"
    end
    return "fine"
end

return Furnace
