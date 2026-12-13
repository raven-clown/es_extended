local Group = {}
AdminGroup = Group

Group.MAX_BUCKET = 65535

local PERMS <const> = {
    bring = "teleport",
    back = "teleport",
    heal = "heal",
    revive = "heal",
    freeze = "freeze",
    unfreeze = "freeze",
    bucket = "bucket",
}

local HELPS <const> = { heal = true, revive = true }

function Group.perm(op)
    return op and PERMS[op] or nil
end

function Group.helps(op)
    return HELPS[op] == true
end

function Group.bucket(v)
    v = tonumber(v)
    if not v or v ~= v or v % 1 ~= 0 or v < 0 or v > Group.MAX_BUCKET then
        return nil
    end
    return math.tointeger(v)
end

function Group.ring(i, n)
    local perRing = 8
    local ring = math.floor((i - 1) / perRing)
    local slot = (i - 1) % perRing
    local inRing = math.min(perRing, n - ring * perRing)
    local angle = (slot / inRing) * 2 * math.pi
    local dist = 1.5 + ring * 1.2
    return { x = math.cos(angle) * dist, y = math.sin(angle) * dist }
end

function Group.near(list, center, radius, skip)
    local out = {}
    for _, p in ipairs(list) do
        if p.id ~= skip then
            local dx, dy, dz = p.x - center.x, p.y - center.y, p.z - center.z
            local d = math.sqrt(dx * dx + dy * dy + dz * dz)
            if d <= radius then
                out[#out + 1] = { id = p.id, dist = math.floor(d * 10 + 0.5) / 10 }
            end
        end
    end
    table.sort(out, function(a, b)
        if a.dist ~= b.dist then
            return a.dist < b.dist
        end
        return a.id < b.id
    end)
    return out
end

return Group
