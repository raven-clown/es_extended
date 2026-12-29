HudPlaces = {}

--@ Which positions of raven_notify have to make room, and what to tell it when that changes

---@param now table { shown, mode = nil on foot, map }
---@param places table<string, table<string, number[]>> foot, corner, middle and map
---@return table<string, number[]>
function HudPlaces.of(now, places)
    local out = {}
    if not now.shown then
        return out
    end
    for position, at in pairs(places[now.mode or "foot"] or {}) do
        out[position] = at
    end
    if now.map then
        for position, at in pairs(places.map or {}) do
            out[position] = at
        end
    end
    return out
end

---@return table<string, number[]|false> steps false puts the position back
function HudPlaces.steps(before, after)
    local out = {}
    for position, at in pairs(after) do
        local old = before[position]
        if not old or old[1] ~= at[1] or old[2] ~= at[2] then
            out[position] = at
        end
    end
    for position in pairs(before) do
        if not after[position] then
            out[position] = false
        end
    end
    return out
end

return HudPlaces
