PoliceTerm = {}

--@ The time of a prisoner. left is right at the moment seen, from there it runs while it runs

local Term = PoliceTerm

---@param row table { left, seen, here } in seconds, seen is a moment of os.time
---@param offline string "stop" or "run"
---@return integer seconds
function Term.left(row, now, offline)
    if not row.here and offline ~= "run" then
        return row.left
    end
    return math.max(0, row.left - math.max(0, now - row.seen))
end

--@ Writes down how much is left right now. Has to run before anything about the row changes
function Term.mark(row, now, offline)
    row.left, row.seen = Term.left(row, now, offline), now
    return row
end

--@ More time for somebody who is in jail already
---@param seconds integer
---@param most integer seconds they can have left
---@return integer added
function Term.add(row, seconds, most)
    local before = row.left
    row.left = math.max(before, math.min(most, before + seconds))
    row.total = row.total + row.left - before
    return row.left - before
end

--@ Less time
---@param seconds integer
---@return integer taken
function Term.cut(row, seconds)
    local taken = math.max(0, math.min(row.left, seconds))
    row.left, row.total = row.left - taken, row.total - taken
    return taken
end

--@ The place for a time: the one that was asked for, or the first one that takes so many minutes
---@param places table[] settings.places in their order
---@param id string|nil
---@return table|nil
function Term.place(places, id, minutes)
    for _, place in ipairs(places) do
        if place.enable and (not id or place.id == id) and (place.most == 0 or minutes <= place.most) then
            return place
        end
    end
    return nil
end

---@param at table { x, y }
---@return boolean
function Term.inside(place, at)
    return (at.x - place.center.x) ^ 2 + (at.y - place.center.y) ^ 2 <= place.radius ^ 2
end

return Term
