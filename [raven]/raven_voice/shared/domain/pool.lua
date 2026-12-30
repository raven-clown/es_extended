VoicePool = {}

--@ Every player sits in a voice channel of their own. This hands the numbers out and takes them back

local REST <const> = 128

---@param last integer the highest number
---@param rest? integer how many given back numbers wait before one of them is used again, so nobody hears the player before
---@return table
function VoicePool.new(last, rest)
    rest = rest or REST
    local ownerOf, numberOf = {}, {}
    local free, head, tail = {}, 1, 0
    local top, used = 0, 0

    local pool = {}

    local function take()
        local number = free[head]
        free[head] = nil
        head = head + 1
        return number
    end

    ---@return integer? number nil when every number is taken
    function pool.give(id)
        if numberOf[id] then
            return numberOf[id]
        end
        local waiting = tail - head + 1
        local number
        if waiting > rest or (top >= last and waiting > 0) then
            number = take()
        elseif top < last then
            top = top + 1
            number = top
        else
            return nil
        end
        ownerOf[number], numberOf[id] = id, number
        used = used + 1
        return number
    end

    ---@return integer? number the one that is free now
    function pool.back(id)
        local number = numberOf[id]
        if not number then
            return nil
        end
        ownerOf[number], numberOf[id] = nil, nil
        used = used - 1
        tail = tail + 1
        free[tail] = number
        return number
    end

    function pool.of(id)
        return numberOf[id]
    end

    function pool.owner(number)
        return ownerOf[number]
    end

    function pool.used()
        return used
    end

    --@ Gives back what belongs to nobody any more
    ---@param here fun(id: integer): boolean
    ---@return integer[] ids
    function pool.sweep(here)
        local lost = {}
        for id in pairs(numberOf) do
            if not here(id) then
                lost[#lost + 1] = id
            end
        end
        for i = 1, #lost do
            pool.back(lost[i])
        end
        return lost
    end

    return pool
end

return VoicePool
