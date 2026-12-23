SquadChanges = {}

--@ Remembers what was sent of a squad in each dimension and finds out what to send next

local function turned(a, b)
    local by = math.abs(a - b) % 360
    return by > 180 and 360 - by or by
end

---@param options table { move, turn }, turn is false when nobody sees where a member looks
function SquadChanges.new(options)
    local self = {}
    local sent = {}
    local far <const> = (options.move or 0) ^ 2

    local function same(old, new)
        if old.kind ~= new.kind or old.dead ~= new.dead then
            return false
        end
        local x, y, z = old.x - new.x, old.y - new.y, old.z - new.z
        local moved = x * x + y * y + z * z
        if moved > 0 and moved >= far then
            return false
        end
        return not options.turn or old.heading == new.heading or turned(old.heading, new.heading) < options.turn
    end

    --@ now = { [dimension] = { [playerId] = record } }
    ---@return table { [dimension] = bytes }, only dimensions where something changed
    ---@return table { [dimension] = playerId[] } who was not there before
    function self.next(now)
        local out, came = {}, {}
        for place, records in pairs(now) do
            local before = sent[place] or {}
            local parts, new = {}, {}
            for id, record in pairs(records) do
                if not before[id] or not same(before[id], record) then
                    parts[#parts + 1] = SquadWire.pack(id, record)
                    if not before[id] then
                        came[place] = came[place] or {}
                        table.insert(came[place], id)
                    end
                    new[id] = record
                end
            end
            --@ Not on the way, a record that can not be packed would leave the others marked as sent
            for id, record in pairs(new) do
                before[id] = record
            end
            sent[place] = before
            if #parts > 0 then
                out[place] = parts
            end
        end
        for place, before in pairs(sent) do
            local records = now[place] or {}
            local parts = out[place] or {}
            for id in pairs(before) do
                if not records[id] then
                    before[id] = nil
                    parts[#parts + 1] = SquadWire.pack(id)
                end
            end
            if not next(before) then
                sent[place] = nil
            end
            out[place] = #parts > 0 and parts or nil
        end
        for place, parts in pairs(out) do
            out[place] = table.concat(parts)
        end
        return out, came
    end

    ---@return integer[]
    function self.players(place)
        local out = {}
        for id in pairs(sent[place] or {}) do
            out[#out + 1] = id
        end
        return out
    end

    --@ Everybody there, for someone who just began to look
    ---@return string
    function self.all(place)
        local parts = {}
        for id, record in pairs(sent[place] or {}) do
            parts[#parts + 1] = SquadWire.pack(id, record)
        end
        return table.concat(parts)
    end

    return self
end

return SquadChanges
