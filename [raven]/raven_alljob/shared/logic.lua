local Logic = {}
AllJobLogic = Logic

local function curveOf(curve)
    curve = curve or {}
    return math.max(1, math.floor(tonumber(curve.max) or 30)), tonumber(curve.base) or 100, tonumber(curve.growth) or 1.5
end

function Logic.need(level, curve)
    local max, base, growth = curveOf(curve)
    if level >= max then
        return 0
    end
    return math.max(1, math.floor(base * level ^ growth + 0.5))
end

function Logic.totalFor(level, curve)
    local max = curveOf(curve)
    level = math.min(math.max(1, math.floor(level)), max)
    local total = 0
    for l = 1, level - 1 do
        total = total + Logic.need(l, curve)
    end
    return total
end

function Logic.levelsOn(curve)
    return not (type(curve) == "table" and curve.enabled == false)
end

function Logic.levelOf(xp, curve)
    if not Logic.levelsOn(curve) then
        return 1, 0, 0
    end
    local max = curveOf(curve)
    xp = math.max(0, math.floor(tonumber(xp) or 0))
    local level = 1
    while level < max do
        local need = Logic.need(level, curve)
        if xp < need then
            return level, xp, need
        end
        xp = xp - need
        level = level + 1
    end
    return max, 0, 0
end

function Logic.addXp(xp, gain, curve)
    xp = math.max(0, math.floor(tonumber(xp) or 0))
    if not Logic.levelsOn(curve) then
        return xp, 1, 1, 0
    end
    local max = curveOf(curve)
    gain = math.max(0, math.floor(tonumber(gain) or 0))
    local cap = Logic.totalFor(max, curve)
    local before = Logic.levelOf(xp, curve)
    local after = math.min(cap, xp + gain)
    return after, before, (Logic.levelOf(after, curve)), after - xp
end

Logic.PERK_DEFAULTS = { speed = 1.0, yield = 0, chance = 0, chanceCount = 1, limit = 0, move = 1.0, sprint = 1.0 }

function Logic.perks(list, level)
    local out = {}
    for k, v in pairs(Logic.PERK_DEFAULTS) do
        out[k] = v
    end
    if type(list) ~= "table" then
        return out
    end
    local sorted = {}
    for i = 1, #list do
        sorted[i] = list[i]
    end
    table.sort(sorted, function(a, b)
        return (a.level or 1) < (b.level or 1)
    end)
    for i = 1, #sorted do
        local p = sorted[i]
        if (p.level or 1) > level then
            break
        end
        for k, v in pairs(p) do
            if k ~= "level" then
                out[k] = v
            end
        end
    end
    out.move = math.max(1.0, math.min(1.15, tonumber(out.move) or 1.0))
    out.sprint = math.max(1.0, math.min(1.49, tonumber(out.sprint) or 1.0))
    return out
end

function Logic.trackOf(job)
    return job.track or job.id
end

function Logic.limitWith(info, perks)
    if not info then
        return nil
    end
    local limit = tonumber(info.limit)
    if not limit or limit < 0 then
        return info
    end
    local extra = math.max(0, math.floor(tonumber(perks and perks.limit) or 0))
    if extra == 0 then
        return info
    end
    return { weight = info.weight, label = info.label, limit = limit + extra }
end

function Logic.duration(base, perks, floor)
    base = tonumber(base) or 2000
    local speed = perks and tonumber(perks.speed) or 1.0
    return math.max(math.floor(tonumber(floor) or 0), math.floor(base * speed + 0.5))
end

function Logic.needList(needs)
    local out = {}
    if type(needs) ~= "table" then
        return out
    end
    for i = 1, #needs do
        local n = needs[i]
        if type(n) == "string" then
            out[#out + 1] = { item = n, breaks = 0 }
        elseif type(n) == "table" and type(n.item) == "string" then
            out[#out + 1] = { item = n.item, breaks = math.max(0, math.min(100, tonumber(n.breaks) or 0)) }
        end
    end
    return out
end

function Logic.wear(needs, rand)
    local out = {}
    local list = Logic.needList(needs)
    for i = 1, #list do
        local n = list[i]
        if n.breaks > 0 and rand(1, 100) <= n.breaks then
            out[#out + 1] = n.item
        end
    end
    return out
end

function Logic.gate(job, ctx)
    local reasons = {}
    if job.vip and not ctx.vip then
        reasons[#reasons + 1] = { kind = "vip" }
    end
    local needs = Logic.needList(job.needs)
    for i = 1, #needs do
        local name = needs[i].item
        if not (ctx.has and ctx.has(name)) then
            reasons[#reasons + 1] = { kind = "item", item = name }
        end
    end
    if type(job.requires) == "table" and ctx.levels ~= false then
        local names = {}
        for name in pairs(job.requires) do
            names[#names + 1] = name
        end
        table.sort(names)
        for i = 1, #names do
            local name = names[i]
            local need = math.floor(tonumber(job.requires[name]) or 1)
            local have = ctx.levels and ctx.levels[name] or 1
            if have < need then
                reasons[#reasons + 1] = { kind = "level", job = name, level = need, have = have }
            end
        end
    end
    return #reasons == 0, reasons
end

function Logic.unlockedPoint(point, level)
    return point ~= nil and (point.level or 1) <= level
end

function Logic.ready(cool, index, now)
    local at = cool and cool[index]
    return at == nil or now >= at
end

function Logic.use(cool, index, now, respawn)
    cool[index] = now + math.max(0, math.floor(tonumber(respawn) or 0))
    return cool[index]
end

function Logic.limited(store, key, now, gap)
    local last = store[key]
    if last and now - last < gap then
        return true
    end
    store[key] = now
    return false
end

function Logic.begin(pending, key, data, now, late)
    local old = pending[key]
    if old and now - old.at <= old.duration + late then
        return nil, "busy"
    end
    data.at = now
    pending[key] = data
    return data
end

function Logic.finish(pending, key, token, now, grace, late)
    local p = pending[key]
    if not p or p.token ~= token then
        return nil, "none"
    end
    pending[key] = nil
    local elapsed = now - p.at
    if elapsed < p.duration - grace then
        return nil, "early", p
    end
    if elapsed > p.duration + late then
        return nil, "late", p
    end
    return p
end

function Logic.roll(range, rnd)
    if type(range) == "number" then
        return math.max(0, math.floor(range))
    end
    if type(range) ~= "table" then
        return 1
    end
    local lo = math.floor(tonumber(range[1] or range.min) or 1)
    local hi = math.floor(tonumber(range[2] or range.max) or lo)
    if hi < lo then
        lo, hi = hi, lo
    end
    return rnd(lo, hi)
end

function Logic.boost(boosters, holds)
    local best = 1
    for i = 1, #(boosters or {}) do
        local b = boosters[i]
        local m = tonumber(b.multiplier) or 1
        if m > best and holds(b.item) then
            best = m
        end
    end
    return best
end

function Logic.amount(job, point, perks, multiplier, rnd)
    local base = Logic.roll(job.amount, rnd)
    if base <= 0 then
        return 0
    end
    local extra = (perks.yield or 0) + (point and point.yield or 0)
    if (perks.chance or 0) > 0 and rnd(1, 100) <= perks.chance then
        extra = extra + math.max(1, math.floor(tonumber(perks.chanceCount) or 1))
    end
    return math.floor((base + extra) * (multiplier or 1))
end

function Logic.bonus(list, rnd)
    local out = {}
    for i = 1, #(list or {}) do
        local b = list[i]
        if rnd(1, 100) <= (tonumber(b.chance) or 100) then
            local n = Logic.roll(b.amount or 1, rnd)
            if n > 0 then
                out[#out + 1] = { item = b.item, count = n }
            end
        end
    end
    return out
end

function Logic.fit(count, info, owned, weight, maxWeight)
    if not info then
        return 0
    end
    local fit = count
    local per = tonumber(info.weight) or 0
    if per > 0 then
        fit = math.min(fit, math.floor(((tonumber(maxWeight) or 0) - (tonumber(weight) or 0)) / per + 1e-9))
    end
    local limit = tonumber(info.limit)
    if limit and limit >= 0 then
        fit = math.min(fit, limit - (tonumber(owned) or 0))
    end
    return math.max(0, fit)
end

function Logic.trunkRoom(usage, info)
    if not usage or (usage.capacity or 0) <= 0 then
        return 0
    end
    local free = usage.capacity - (usage.used or 0)
    if free <= 0 then
        return 0
    end
    if usage.mode == "weight" then
        local per = info and tonumber(info.weight) or 0
        if per <= 0 then
            return math.huge
        end
        return math.floor(free / per + 1e-9)
    end
    return math.floor(free)
end

function Logic.split(count, trunkRoom, playerRoom)
    count = math.max(0, math.floor(count))
    local trunk = math.min(count, math.max(0, trunkRoom or 0))
    local player = math.min(count - trunk, math.max(0, playerRoom or 0))
    return { trunk = trunk, player = player, lost = count - trunk - player }
end

function Logic.trunkStatus(kind, usage, plate)
    if kind ~= "linked" or not usage then
        return { state = kind }
    end
    local capacity = usage.capacity or 0
    local used = math.min(usage.used or 0, capacity)
    return {
        state = "linked",
        plate = plate,
        used = used,
        capacity = capacity,
        mode = usage.mode or "count",
        full = capacity <= 0 or used >= capacity,
    }
end

function Logic.canTrunk(hook, ...)
    if type(hook) ~= "function" then
        return false
    end
    local ok, allowed = pcall(hook, ...)
    return ok and allowed == true
end

local MODES <const> = {
    nearby = { nearby = true, garage = false },
    garage = { nearby = false, garage = true },
    both = { nearby = true, garage = true },
}

function Logic.trunkSetup(job, trunk)
    if job.trunk == false or type(trunk) ~= "table" then
        return nil
    end
    local own = type(job.trunk) == "table" and job.trunk or {}
    local mode = own.mode
    if mode == nil then
        mode = trunk.mode
    end
    if mode == nil then
        mode = "nearby"
    end
    local m = MODES[mode]
    if not m then
        return nil
    end
    local rules = {}
    for k, v in pairs(type(trunk.rules) == "table" and trunk.rules or {}) do
        rules[k] = v
    end
    for k, v in pairs(type(own.rules) == "table" and own.rules or {}) do
        rules[k] = v
    end
    for k, v in pairs(rules) do
        if v == false then
            rules[k] = nil
        end
    end
    return { mode = mode, nearby = m.nearby, garage = m.garage, rules = rules }
end

function Logic.checkVehicle(rules, fns, vehicle, ctx)
    if not vehicle then
        return false, "none"
    end
    local keys = {}
    for k in pairs(rules) do
        keys[#keys + 1] = k
    end
    table.sort(keys)
    for i = 1, #keys do
        local key = keys[i]
        local fn = fns[key]
        if type(fn) ~= "function" then
            return false, key
        end
        local ok, pass, why = pcall(fn, vehicle, rules[key], ctx)
        if not ok or pass ~= true then
            return false, ok and type(why) == "string" and why or key
        end
    end
    return true
end

local modelSets = {}

function Logic.modelIn(list, model, hash)
    if list == nil or model == nil then
        return false
    end
    local set = modelSets[list]
    if not set then
        set = {}
        local items = type(list) == "table" and list or { list }
        for i = 1, #items do
            local v = items[i]
            set[type(v) == "number" and v or hash(v)] = true
        end
        modelSets[list] = set
    end
    return set[model] == true
end

function Logic.listHas(list, value)
    if value == nil then
        return false
    end
    if type(list) ~= "table" then
        return list == value
    end
    for i = 1, #list do
        if list[i] == value then
            return true
        end
    end
    return false
end

local STORED_TYPES <const> = { boat = "boat", aircraft = "plane", plane = "plane", heli = "heli" }

function Logic.storedType(kind, learned)
    return learned or STORED_TYPES[kind] or "automobile"
end

local function statusMatches(rule, value)
    if rule.below and value >= rule.below then
        return false
    end
    if rule.above and value <= rule.above then
        return false
    end
    return true
end

function Logic.statusSpeed(list, values)
    if type(list) ~= "table" or type(values) ~= "table" then
        return nil
    end
    local speed
    for name, def in pairs(list) do
        local value = tonumber(values[name])
        local effects = type(def) == "table" and def.effects
        if value and type(effects) == "table" then
            for i = 1, #effects do
                local rule = effects[i]
                local s = tonumber(rule.speed)
                if s and (not speed or s < speed) and statusMatches(rule, value) then
                    speed = s
                end
            end
        end
    end
    return speed
end

function Logic.moveRate(move, statusSpeed)
    move = tonumber(move) or 1.0
    if statusSpeed then
        return move * statusSpeed
    end
    return move
end

function Logic.vehicleSend(trunk, ids, lastKey, lastAt, now, every)
    if type(trunk) == "table" and trunk.final then
        return nil
    end
    local list = ids
    if type(trunk) == "table" and trunk.state == "off" then
        list = table.move(ids, 1, #ids, 1, {})
        table.sort(list)
    end
    local key = table.concat(list, ",")
    if key ~= lastKey or now - lastAt >= every then
        return key
    end
    return nil
end

function Logic.within2d(a, b, limit)
    local dx, dy = a.x - b.x, a.y - b.y
    return dx * dx + dy * dy <= limit * limit
end

return Logic
