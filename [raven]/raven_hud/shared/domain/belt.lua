HudBelt = {}

--@ The seat belt of one player, and when it reminds them

HudBelt.MARK = { none = 0, dim = 1, open = 2, closed = 3 }

local MARK <const> = HudBelt.MARK

---@param rules table { moving, speed = from where it warns, times, every = ms }
---@return table
function HudBelt.new(rules)
    local closed, fitted = false, true
    local beeps, last = 0, nil
    local self = {}

    local function quiet()
        beeps, last = 0, nil
    end

    --@ Another vehicle or another seat, always open at first
    ---@param has boolean The vehicle has belts
    function self.enter(has)
        closed, fitted = false, has
        quiet()
    end

    ---@return boolean opened It was closed until now
    function self.leave()
        local was = closed
        closed, fitted = false, false
        quiet()
        return was
    end

    ---@return boolean changed
    function self.set(on)
        if not fitted or closed == on then
            return false
        end
        closed = on
        quiet()
        return true
    end

    ---@return boolean
    function self.on()
        return closed
    end

    ---@return boolean
    function self.fitted()
        return fitted
    end

    ---@return integer
    function self.mark(speed)
        if not fitted then
            return MARK.none
        elseif closed then
            return MARK.closed
        end
        return speed >= rules.moving and MARK.open or MARK.dim
    end

    --@ A few beeps, then nothing until the vehicle stood once
    ---@return boolean beep
    function self.warn(now, speed)
        if not fitted or closed then
            return false
        elseif speed < rules.moving then
            quiet()
            return false
        elseif speed <= rules.speed or beeps >= rules.times or last and now - last < rules.every then
            return false
        end
        beeps, last = beeps + 1, now
        return true
    end

    return self
end

return HudBelt
