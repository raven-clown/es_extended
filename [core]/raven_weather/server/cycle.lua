local Cycle = {}
WeatherCycle = Cycle

function Cycle.pick(current, entry, valid, rand)
    local pool, total = {}, 0
    for name, weight in pairs(entry and entry.next or {}) do
        weight = math.floor(tonumber(weight) or 0)
        if weight > 0 and valid[name] then
            pool[#pool + 1] = { name = name, weight = weight }
            total = total + weight
        end
    end
    if total <= 0 then
        return current
    end
    table.sort(pool, function(a, b)
        return a.name < b.name
    end)
    local roll = rand(total)
    for i = 1, #pool do
        roll = roll - pool[i].weight
        if roll <= 0 then
            return pool[i].name
        end
    end
    return pool[#pool].name
end

function Cycle.seconds(entry, fallback, rand)
    local span = entry and entry.minutes or fallback
    local lo, hi
    if type(span) == "table" then
        lo, hi = tonumber(span[1]), tonumber(span[2] or span[1])
    else
        lo = tonumber(span)
        hi = lo
    end
    lo = math.max(1, math.floor(lo or 30))
    hi = math.max(lo, math.floor(hi or lo))
    return (lo == hi and lo or rand(lo, hi)) * 60
end

return Cycle
