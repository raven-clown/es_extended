RadioFrequency = {}

--@ A frequency is a whole number of hundredths, 6767 for 67.67. The voice resource only knows whole channels, so a room gets a number
--@ far above every channel somebody could type or a script could have rules for. Room 67 and channel 67 are not the same channel

local STEPS <const> = { [0] = 100, 10, 1 }

---@param rooms table { min, max, decimals, numbers }
---@param book table RadioBook
function RadioFrequency.new(rooms, book)
    rooms = type(rooms) == "table" and rooms or {}
    local function whole(value, usual)
        local number = tonumber(value)
        return number and number == number and math.abs(number) < 1e9 and math.floor(number + 0.5) or usual
    end
    local min = math.max(1, whole((tonumber(rooms.min) or 1) * 100, 100))
    local max = math.max(min, whole((tonumber(rooms.max) or 999.99) * 100, 99999))
    local step = STEPS[whole(rooms.decimals, 2)] or 1
    local above = math.max(whole(rooms.numbers, 1000000), book.highest)

    local self = { min = min, max = max, decimals = step == 100 and 0 or step == 10 and 1 or 2 }

    --@ What a player typed: "67.67", "67,6" or 67
    ---@return integer|nil frequency
    function self.read(text)
        if type(text) == "number" then
            text = ("%.2f"):format(text)
        end
        if type(text) ~= "string" or #text > 12 then
            return nil
        end
        local before, after = text:match("^%s*(%d+)[%.,]?(%d*)%s*$")
        if not before or #before > 7 or #after > 2 and after:sub(3):find("[^0]") then
            return nil
        end
        return math.tointeger(tonumber(before)) * 100 + math.tointeger(tonumber((after .. "00"):sub(1, 2)))
    end

    --@ Whether a room can have this frequency: within the limits, and not one of config.channels.lua
    ---@return boolean fits, string|nil why
    function self.fits(frequency)
        if math.type(frequency) ~= "integer" or frequency < min or frequency > max or frequency % step ~= 0 then
            return false, "bad_frequency"
        end
        local open = self.open(frequency)
        if open and book.has(open) then
            return false, "room_fixed"
        end
        return true
    end

    --@ The channel of a room with this frequency
    ---@return integer channel
    function self.channel(frequency)
        return above + frequency
    end

    --@ The channel everybody can type that is written the same way, nil with decimals
    ---@return integer|nil channel
    function self.open(frequency)
        return frequency % 100 == 0 and frequency // 100 or nil
    end

    --@ Whether only a room can be on this channel
    ---@return boolean
    function self.isRoom(channel)
        return math.type(channel) == "integer" and channel > above and channel <= above + 10000000
    end

    --@ How a channel is written: "5" for a channel and for the room 5.00, "67.67" for a room with decimals
    ---@return string
    function self.text(channel)
        if not self.isRoom(channel) then
            return tostring(channel)
        end
        local frequency = channel - above
        return frequency % 100 == 0 and tostring(frequency // 100) or ("%d.%02d"):format(frequency // 100, frequency % 100)
    end

    ---@return integer|nil frequency of the channel of a room
    function self.of(channel)
        return self.isRoom(channel) and channel - above or nil
    end

    return self
end

return RadioFrequency
