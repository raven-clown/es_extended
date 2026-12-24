GangTogether = {}

--@ Channels for gangs, and how a gang looks on the map

local Together = GangTogether

---@return integer color 0xRRGGBBAA, as blips of the game take it
function Together.blip(color)
    return ((tonumber(color, 16) or 0x8a92a0) << 8) | 0xff
end

--@ Gives channels out. A gang asks for the one its number points at, so it has the same one after a restart unless that is taken
---@param first integer
---@param last integer
function Together.channels(first, last)
    local self = {}
    local size = math.max(0, last - first + 1)
    local of, by = {}, {}

    ---@return integer|nil channel nil when none is free
    function self.of(id)
        if of[id] then
            return of[id]
        end
        for step = 0, size - 1 do
            local channel = first + (id - 1 + step) % size
            if not by[channel] then
                of[id], by[channel] = channel, id
                return channel
            end
        end
    end

    function self.free(id)
        if of[id] then
            by[of[id]] = nil
            of[id] = nil
        end
    end

    return self
end

return Together
