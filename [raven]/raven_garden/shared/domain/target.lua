GardenTarget = {}

--@ What a player can do with the plant in front of them. Only what the plate shows, the server decides for itself

local Target, Growth, Wire = GardenTarget, GardenGrowth, GardenWire

---@param look table { kind = of settings.kinds, food, mine, grown, water }
---@param has table { water, can, food }: a can with water, any can at all, a fertiliser
---@return integer|nil use what the key does, a number of GardenWire
---@return string|nil text of the key, or what is missing when the key does nothing
---@return boolean feed
function Target.offer(settings, look, has)
    local features, kind = settings.features, look.kind
    if look.grown >= kind.need then
        if look.mine then
            return Wire.HARVEST, "do_harvest", false
        elseif features.theft then
            return Wire.HARVEST, "do_steal", false
        end
        return nil, nil, false
    elseif not look.mine and not features.help then
        return nil, nil, false
    end
    local feed = features.fertiliser ~= false and look.food == 0 and has.food == true
    if look.water > kind.full * settings.water.again then
        return nil, nil, feed
    elseif has.water then
        return Wire.WATER, "do_water", feed
    end
    return nil, has.can and "can_empty" or "can_none", feed
end

--@ The numbers on the plate. Whole percent and minutes, so it only changes when somebody could see it
---@return table { percent, ready, water = percent of a full watering, dry, left = minutes, -1 while it waits for water }
function Target.numbers(settings, look, rate)
    local kind = look.kind
    local ready, dry = look.grown >= kind.need, look.water <= 0
    return {
        percent = Growth.percent(look.grown, kind.need),
        ready = ready,
        dry = dry and not ready,
        water = math.min(100, (look.water * 100 + kind.full - 1) // kind.full),
        left = ready and 0 or dry and -1 or Growth.left(look.grown, kind.need, rate) // 60,
    }
end

return Target
