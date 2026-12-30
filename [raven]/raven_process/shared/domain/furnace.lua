ProcessFurnace = {}

--@ A furnace is a row with the second it was filled in. Nothing runs while it burns, everything is worked out when somebody looks

local Furnace, Rules, Marks = ProcessFurnace, ProcessRules, RavenMarks

--@ BEGUN  the raw goods may or may not have left the bag yet
--@ OWED   somebody takes something out right now
--@ BURNS  filled, what is ready follows from the time
Furnace.BEGUN, Furnace.OWED, Furnace.BURNS = Marks.BEGUN, Marks.OWED, 5

--@ The last round that is ready, counted from the first one. What was taken out stays done, also when the clock of the machine was set back
function Furnace.ready(row, now)
    return math.min(row.rounds, math.max(row.taken, math.max(0, (now - row.since) * 1000) // row.duration))
end

--@ What a round gives. It was settled the moment the furnace was filled
---@return table main, table bonus
function Furnace.yield(recipe, row, round)
    local main, bonus = Rules.yield(recipe, Rules.dice(row.seed, round), row.extra)
    return main, bonus
end

--@ What comes out after some rounds: as many as fit as a whole. When not even one does and a bonus may be skipped, it is the main
--@ things, with as much of the bonus as still fits
---@param upto integer the last round that is ready
---@param rest table[] raw goods that go back as well. They only come out together with everything that is ready
---@return integer|nil rounds, table gives, string|nil lost what of a bonus had no room, or why without rounds, string|nil name
function Furnace.out(recipe, row, upto, rest, held, room)
    local mains, wholes, bonus = {}, {}, {}
    for round = row.taken + 1, upto do
        local main, more = Furnace.yield(recipe, row, round)
        local i = #mains + 1
        mains[i], bonus[i], wholes[i] = main, more, Rules.merge(main, more)
    end
    local skip = recipe.bonusFull ~= "stop"
    if rest then
        local all = Rules.merge(rest, table.unpack(wholes))
        local why, name = Rules.fits({}, all, held, room)
        if not why then
            return #mains, all
        end
        all = Rules.merge(rest, table.unpack(mains))
        if not skip or Rules.fits({}, all, held, room) then
            return nil, {}, why, name
        end
        return #mains, Rules.top({}, all, Rules.merge(table.unpack(bonus)), held, room)
    end
    local fit, gives, why, name = Rules.largest(wholes, held, room)
    if fit > 0 then
        return fit, gives
    end
    if skip then
        fit, gives, why, name = Rules.largest(mains, held, room)
    end
    if fit < 1 then
        return nil, {}, why, name
    end
    return fit, Rules.top({}, gives, Rules.merge(table.unpack(bonus, 1, fit)), held, room)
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

--@ Whether a round of this recipe takes what went into the furnace. With another recipe under the old name nobody can say what comes out
function Furnace.same(recipe, uses)
    if not uses then
        return true
    end
    local now, before = Rules.merge(recipe.takes), uses.takes or {}
    if #now ~= #before then
        return false
    end
    local at = {}
    for i = 1, #before do
        at[before[i][1] .. ":" .. before[i][2]] = before[i][3]
    end
    for i = 1, #now do
        if at[now[i].kind .. ":" .. now[i].name] ~= now[i].count then
            return false
        end
    end
    return true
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

--@ Everything that went in, for a furnace whose recipe is not in the config any more or takes something else now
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
