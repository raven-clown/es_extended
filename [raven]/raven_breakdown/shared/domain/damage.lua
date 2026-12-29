BreakdownDamage = {}

--@ What a crash does to an engine. Health is { engine, body, tank }, 1000 is new

local Damage = BreakdownDamage

local NEW <const> = 1000.0
--@ Health is kept in less digits by the game than here, so a value read back is a little off
local EPSILON <const> = 0.05
--@ Over the network it arrives rounded
local ROUNDED <const> = 1.0

local function clamp(value, least, most)
    if value ~= value then
        return least
    end
    return math.max(least, math.min(most, value)) + 0.0
end

---@param engine number
---@param floor number
---@return boolean
function Damage.isDead(engine, floor)
    return engine <= floor + EPSILON
end

--@ A look at a car where no loss counts as a crash. An engine that was running out goes on with it
---@param now table
---@param health table { floor, tank }
---@param last table|nil
---@param seconds number|nil Since the last look
---@return table health
function Damage.first(now, health, last, seconds)
    local out = {
        engine = clamp(now.engine, health.floor, NEW),
        body = clamp(now.body, 0, NEW),
        tank = clamp(now.tank, health.tank, NEW),
    }
    if last and last.drain and now.engine <= last.engine + EPSILON then
        out.engine = clamp(out.engine - last.drain * (seconds or 0), health.floor, NEW)
        out.drain = not Damage.isDead(out.engine, health.floor) and last.drain or nil
    end
    return out
end

---@param before table
---@param now table
---@return boolean
function Damage.repaired(before, now)
    return now.engine > before.engine + EPSILON or now.body > before.body + EPSILON or now.tank > before.tank + EPSILON
end

--@ The same for a car somebody else drives
---@return boolean
function Damage.looksDead(engine, floor)
    return engine < floor + ROUNDED
end

--@ What the engine loses for what happened between two looks
---@param last table
---@param now table
---@param crash table|false features.crash
---@param class number
---@return number|nil loss nil when there was no crash
function Damage.hit(last, now, crash, class)
    if not crash then
        return nil
    end
    local engine, body, tank = last.engine - now.engine, last.body - now.body, last.tank - now.tank
    local most = math.max(engine, body, tank)
    if most < crash.ignore or most <= EPSILON then
        return nil
    end
    return math.max(engine * crash.engine, body * crash.body, tank * crash.tank, 0) * class
end

--@ The health of the car after a look
---@param last table { engine, body, tank, drain }
---@param now table What the game says
---@param hit number|nil What Damage.hit returned, nil leaves what the game did
---@param rules table { health, features }
---@param seconds number Since the last look
---@param running boolean The engine runs
---@return table health { engine, body, tank, drain = health lost each second until the engine is dead }
function Damage.step(last, now, hit, rules, seconds, running)
    local floor, features = rules.health.floor, rules.features
    local repaired = now.engine > last.engine + EPSILON
    local out = {
        body = clamp(now.body, 0, NEW),
        tank = clamp(now.tank, rules.health.tank, NEW),
        drain = not repaired and last.drain or nil,
    }
    local engine = now.engine
    if hit then
        local before = math.max(last.engine, now.engine)
        engine = before - hit
        local sputter = features.sputter
        if sputter and engine <= floor and before > floor + sputter.left + EPSILON then
            engine = floor + sputter.left
            out.drain = sputter.left / sputter.seconds
        end
    elseif out.drain then
        engine = math.min(engine, last.engine) - out.drain * seconds
    elseif features.cascade and running and engine < features.cascade.below then
        engine = engine - features.cascade.loss * seconds
    end
    out.engine = clamp(engine, floor, NEW)
    if Damage.isDead(out.engine, floor) then
        out.engine, out.drain = floor + 0.0, nil
    end
    return out
end

--@ How much of the power is left. It falls in steps, so the handling only changes now and then
---@param engine number
---@param floor number
---@param features table
---@return number factor
function Damage.power(engine, floor, features)
    if features.limp and Damage.isDead(engine, floor) then
        return features.limp.power
    end
    local power = features.power
    if not power or engine >= power.from or power.from <= floor then
        return 1.0
    end
    local steps = math.max(1, math.floor(power.steps))
    local worn = math.min(1.0, (power.from - engine) / (power.from - floor))
    return 1.0 - (1.0 - power.least) * math.ceil(worn * steps - 1e-9) / steps
end

return Damage
