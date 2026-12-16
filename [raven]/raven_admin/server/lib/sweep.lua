local Sweep = {}
AdminSweep = Sweep

function Sweep.plate(text)
    if type(text) ~= "string" then
        return nil
    end
    return (text:gsub("^%s+", ""):gsub("%s+$", "")):upper()
end

function Sweep.radius(v, max)
    v = tonumber(v)
    if not v or v ~= v or v <= 0 or v > max then
        return nil
    end
    return v
end

function Sweep.near(list, center, radius)
    local out = {}
    local r2 = radius * radius
    for _, v in ipairs(list) do
        local dx, dy, dz = v.x - center.x, v.y - center.y, (v.z or 0) - (center.z or 0)
        if dx * dx + dy * dy + dz * dz <= r2 then
            out[#out + 1] = v
        end
    end
    return out
end

function Sweep.guard(list, gap)
    local g2 = gap * gap
    local busy = {}
    for _, v in ipairs(list) do
        if v.occupied then
            busy[#busy + 1] = v
        end
    end
    for _, v in ipairs(list) do
        if v.attached then
            v.held = true
        elseif not v.occupied then
            for _, b in ipairs(busy) do
                local dx, dy, dz = v.x - b.x, v.y - b.y, (v.z or 0) - (b.z or 0)
                if dx * dx + dy * dy + dz * dz <= g2 then
                    v.held = true
                    break
                end
            end
        end
    end
    return list
end

function Sweep.plan(list, center, radius, isOwned)
    local out = { store = {}, delete = {}, busy = 0 }
    for _, v in ipairs(Sweep.near(list, center, radius)) do
        if v.occupied or v.held then
            out.busy = out.busy + 1
        else
            local plate = Sweep.plate(v.plate)
            if plate and isOwned(plate) then
                out.store[#out.store + 1] = { id = v.id, plate = plate }
            else
                out.delete[#out.delete + 1] = v.id
            end
        end
    end
    return out
end

return Sweep
