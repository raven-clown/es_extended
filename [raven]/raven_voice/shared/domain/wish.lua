VoiceWish = {}

--@ What a channel may be, and how often somebody may ask

---@param value any
---@param highest number
---@return number? channel nil for anything that is no channel. Whole numbers come back as integers, decimals stay
function VoiceWish.channel(value, highest)
    local number = tonumber(value)
    if not number or number ~= number or number < 0 or number > highest then
        return nil
    end
    return math.tointeger(number) or number
end

--@ Lets the first ones through at once and holds the rest back. Of those only the last one counts
---@param limit table { times, ms }
---@param later fun(ms: integer, fn: function)
---@param now fun(): integer
---@return table
function VoiceWish.pace(limit, later, now)
    local times, ms = limit[1], limit[2]
    local seen = {}
    local pace = {}

    ---@param run fun(value: any) runs now or when it is their turn again
    ---@return boolean now
    function pace.ask(id, value, run)
        local one = seen[id]
        local time = now()
        if not one or time - one.since >= ms then
            one = { since = time, count = 0, held = one and one.held, wish = one and one.wish, run = one and one.run }
            seen[id] = one
        end
        if one.held then
            one.wish, one.run = value, run
            return false
        end
        one.count = one.count + 1
        if one.count <= times then
            run(value)
            return true
        end
        one.held, one.wish, one.run = true, value, run
        later(math.max(1, one.since + ms - time), function()
            local mine = seen[id]
            if not mine or not mine.held then
                return
            end
            local wish, last = mine.wish, mine.run
            seen[id] = { since = now(), count = 1 }
            last(wish)
        end)
        return false
    end

    --@ A script decided something else, or the player left
    function pace.forget(id)
        local one = seen[id]
        if one and one.held then
            one.held, one.wish, one.run = nil, nil, nil
        end
    end

    function pace.leave(id)
        seen[id] = nil
    end

    return pace
end

return VoiceWish
