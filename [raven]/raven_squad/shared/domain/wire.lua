SquadWire = {}

--@ A member travels as 10 bytes: number, kind of vehicle and two marks, place in quarters of a meter, heading.
--@ One that is gone as 3

SquadWire.KINDS = { "default", "automobile", "bike", "boat", "heli", "plane", "submarine", "trailer", "train" }

local DEAD <const>, GONE <const> = 16, 32
local HEAD <const>, BODY <const> = "<I2B", "<i2i2i2B"

local numbers = {}
for i = 1, #SquadWire.KINDS do
    numbers[SquadWire.KINDS[i]] = i
end

---@return integer
function SquadWire.kind(name)
    return numbers[name] or 1
end

local function quarter(value)
    return math.max(-32768, math.min(32767, math.floor(value * 4 + 0.5)))
end

---@param id integer
---@param record table? { x, y, z, heading, kind, dead }, nil for a member who is gone
---@return string
function SquadWire.pack(id, record)
    if not record then
        return HEAD:pack(id, GONE)
    end
    return HEAD:pack(id, record.kind | (record.dead and DEAD or 0))
        .. BODY:pack(quarter(record.x), quarter(record.y), quarter(record.z), math.floor(record.heading / 360 * 256 + 0.5) & 255)
end

---@return table { { id, gone } | { id, x, y, z, heading, kind, dead } }
function SquadWire.unpack(bytes)
    local out, at = {}, 1
    while at <= #bytes do
        local id, marks
        id, marks, at = HEAD:unpack(bytes, at)
        if marks & GONE ~= 0 then
            out[#out + 1] = { id = id, gone = true }
        else
            local x, y, z, heading
            x, y, z, heading, at = BODY:unpack(bytes, at)
            out[#out + 1] = {
                id = id, x = x / 4, y = y / 4, z = z / 4, heading = heading * 360 / 256,
                kind = SquadWire.KINDS[marks & 15] or "default", dead = marks & DEAD ~= 0,
            }
        end
    end
    return out
end

return SquadWire
