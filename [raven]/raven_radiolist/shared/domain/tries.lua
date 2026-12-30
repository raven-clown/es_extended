RadioTries = {}

--@ Wrong passwords. A few are free, after that every wrong one makes the wait twice as long. It is counted for a person over
--@ all rooms, and leaving the server does not start it again

---@param options table { free, wait, longest, forget }, the last three in seconds
---@param clock fun(): integer ms
function RadioTries.new(options, clock)
    --@ [who] = { wrong, untilMs, last }
    local people = {}
    local self = {}

    ---@return integer seconds 0 when they may try now
    function self.wait(who)
        local entry = people[who]
        local left = entry and entry.untilMs - clock() or 0
        return left > 0 and math.ceil(left / 1000) or 0
    end

    ---@return integer seconds until the next try
    function self.wrong(who)
        local now, entry = clock(), people[who]
        if not entry or now - entry.last > options.forget * 1000 then
            entry = { wrong = 0, untilMs = 0 }
            people[who] = entry
        end
        entry.wrong, entry.last = entry.wrong + 1, now
        local over = entry.wrong - options.free
        if over >= 0 then
            entry.untilMs = now + math.floor(math.min(options.longest, options.wait * 2 ^ math.min(over, 20)) * 1000)
        end
        return self.wait(who)
    end

    function self.sweep()
        local now = clock()
        for who, entry in pairs(people) do
            if now > entry.untilMs and now - entry.last > options.forget * 1000 then
                people[who] = nil
            end
        end
    end

    return self
end

return RadioTries
