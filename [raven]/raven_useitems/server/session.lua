local Session = {}
UseSession = Session

function Session.request(items, name, token)
    token = math.tointeger(token)
    if type(name) ~= "string" or not token or token < 1 then
        return nil
    end
    return items[name], token
end

function Session.limited(store, src, now, gap)
    local last = store[src]
    if last and now - last < gap then
        return true
    end
    store[src] = now
    return false
end

function Session.busy(store, src, now, late)
    local old = store[src]
    return old ~= nil and not (late and now - old.at > old.duration + late)
end

function Session.ids(list, max)
    if type(list) ~= "table" then
        return {}
    end
    local out, seen = {}, {}
    for i = 1, math.min(#list, max) do
        local id = math.tointeger(list[i])
        if id and id > 0 and not seen[id] then
            seen[id] = true
            out[#out + 1] = id
        end
    end
    return out
end

function Session.open(store, src, name, def, token, now, extra, late)
    if Session.busy(store, src, now, late) then
        return nil, "busy"
    end
    local s = {
        name = name,
        token = token,
        at = now,
        duration = math.max(0, math.floor(tonumber(def.duration) or 0)),
        target = extra and extra.target,
        from = extra and extra.from,
    }
    store[src] = s
    return s
end

function Session.close(store, src, token, now, grace, late)
    local s = store[src]
    if not s or s.token ~= token then
        return nil, "none"
    end
    store[src] = nil
    local elapsed = now - s.at
    if elapsed < s.duration - grace then
        return nil, "early"
    end
    if elapsed > s.duration + late then
        return nil, "late"
    end
    return s
end

function Session.cancel(store, src, token)
    local s = store[src]
    if s and (token == nil or s.token == token) then
        store[src] = nil
        return true
    end
    return false
end

function Session.sweep(store, now, late)
    for src, s in pairs(store) do
        if now - s.at > s.duration + late then
            store[src] = nil
        end
    end
end

function Session.ammo(current, amount, max, cap)
    current = tonumber(current) or 0
    amount = math.floor(tonumber(amount) or 0)
    if amount <= 0 then
        return nil
    end
    max = tonumber(max) or tonumber(cap)
    if max then
        if current >= max then
            return nil
        end
        return math.min(amount, math.floor(max - current))
    end
    return amount
end

function Session.near(players, center, radius, except)
    local out = {}
    for i = 1, #players do
        local p = players[i]
        if p.id ~= except and p.dead then
            local dx, dy, dz = p.x - center.x, p.y - center.y, p.z - center.z
            if dx * dx + dy * dy + dz * dz <= radius * radius then
                out[#out + 1] = p.id
            end
        end
    end
    table.sort(out)
    return out
end

function Session.within(a, b, limit)
    local dx, dy, dz = a.x - b.x, a.y - b.y, a.z - b.z
    return dx * dx + dy * dy + dz * dz <= limit * limit
end

return Session
