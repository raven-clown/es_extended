RadioBook = {}

--@ The channels of config.channels.lua: which numbers there are, what they are called and who may use them

---@param channels table { min, max, list }
function RadioBook.new(channels)
    channels = type(channels) == "table" and channels or {}
    local min = math.max(1, math.floor(tonumber(channels.min) or 1))
    local max = math.max(min, math.floor(tonumber(channels.max) or 999))
    local list = {}
    for _, entry in ipairs(channels.list or {}) do
        local from = math.tointeger(tonumber(entry[1]))
        if from then
            list[#list + 1] = { from = from, to = math.tointeger(tonumber(entry.to)) or from, rule = entry }
        end
    end

    --@ highest is the highest number in here at all
    local self = { min = min, max = max, highest = max }
    for i = 1, #list do
        self.highest = math.max(self.highest, list[i].to)
    end

    local function find(channel)
        for i = 1, #list do
            if channel >= list[i].from and channel <= list[i].to then
                return list[i].rule
            end
        end
    end

    local function restricted(rule)
        return rule ~= nil and (rule.private or rule.jobs or rule.groups) and true or false
    end

    --@ A named channel may stand outside of min and max
    ---@return boolean
    function self.valid(channel)
        return math.type(channel) == "integer" and channel > 0 and (channel >= min and channel <= max or find(channel) ~= nil)
    end

    --@ Whether the channel is in the list at all, with a name or a rule
    ---@return boolean
    function self.has(channel)
        return find(channel) ~= nil
    end

    ---@return string?
    function self.label(channel)
        local rule = find(channel)
        return rule and rule.label
    end

    ---@return boolean
    function self.names(channel)
        local rule = find(channel)
        return not (rule and rule.names == false)
    end

    ---@return boolean
    function self.allows(channel, person)
        local rule = find(channel)
        if not restricted(rule) then
            return true
        end
        return not rule.private and RadioRules.fits(rule, person)
    end

    --@ The buttons of the radio for this player
    ---@return table[] { number, label }
    function self.buttons(person)
        local out = {}
        for i = 1, #list do
            local entry = list[i]
            if entry.from == entry.to and entry.rule.label and find(entry.from) == entry.rule and self.allows(entry.from, person) then
                out[#out + 1] = { number = entry.from, label = entry.rule.label }
            end
        end
        return out
    end

    --@ Every channel not everyone may use
    ---@return integer[]
    function self.restricted()
        local out, seen = {}, {}
        for i = 1, #list do
            for channel = list[i].from, list[i].to do
                if not seen[channel] and restricted(find(channel)) then
                    out[#out + 1] = channel
                end
                seen[channel] = true
            end
        end
        return out
    end

    return self
end

return RadioBook
