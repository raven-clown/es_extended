local Char = {}
AdminChar = Char

local MAX_COUNT <const> = 2147483647
local MAX_AMMO <const> = 9999

local function whole(v, min, max)
    v = tonumber(v)
    if not v or v ~= v or v % 1 ~= 0 or v < min or v > max then
        return nil
    end
    return math.tointeger(v)
end

local function counted(op, before, amount, cap)
    if op == "add" then
        local n = whole(amount, 1, cap)
        return n and before + n
    elseif op == "remove" then
        local n = whole(amount, 1, before)
        return n and before - n
    end
    return whole(amount, 0, before + cap)
end

function Char.change(p, have, catalog, limits)
    if type(p) ~= "table" or type(p.name) ~= "string" or (p.op ~= "add" and p.op ~= "remove" and p.op ~= "set") then
        return nil, "bad"
    end
    local kind, op = p.kind, p.op
    if kind == "item" or kind == "money" then
        local set = kind == "item" and catalog.items or catalog.accounts
        if not set[p.name] then
            return nil, kind == "item" and "item" or "account"
        end
        local bag = kind == "item" and have.items or have.accounts
        local before = tonumber(bag[p.name]) or 0
        if kind == "item" then
            before = math.tointeger(before) or math.floor(before)
        end
        local after = counted(op, before, p.amount, kind == "item" and limits.items or limits.money)
        if not after or (kind == "item" and after > (limits.maxCount or MAX_COUNT)) then
            return nil, "count"
        end
        if after == before then
            return nil, "same"
        end
        return { kind = kind, name = p.name, before = before, after = after }
    elseif kind == "weapon" then
        local name = p.name:upper()
        if not catalog.weapons[name] then
            return nil, "item"
        end
        local owned = have.weapons[name]
        local before = owned and (math.tointeger(tonumber(owned.ammo) or 0) or 0) or nil
        if op == "remove" then
            if not owned then
                return nil, "missing"
            end
            return { kind = "weapon", name = name, before = before }
        end
        local ammo = whole(p.amount or 0, 0, limits.ammo)
        if not ammo then
            return nil, "count"
        end
        if op == "add" then
            local after = math.min((before or 0) + ammo, limits.maxAmmo or MAX_AMMO)
            if after == before then
                return nil, "same"
            end
            return { kind = "weapon", name = name, before = before, after = after }
        end
        if not owned then
            return nil, "missing"
        end
        if ammo == before then
            return nil, "same"
        end
        return { kind = "weapon", name = name, before = before, after = ammo }
    end
    return nil, "bad"
end

function Char.apply(have, plan)
    if plan.kind == "item" then
        have.items[plan.name] = plan.after > 0 and plan.after or nil
        return { { kind = "item", name = plan.name, delta = plan.after - plan.before, after = plan.after } }
    elseif plan.kind == "money" then
        have.accounts[plan.name] = plan.after
        return { { kind = "account", name = plan.name, delta = plan.after - plan.before, after = plan.after } }
    end
    if plan.after == nil then
        have.weapons[plan.name] = nil
        return { { kind = "weapon", name = plan.name, delta = -1, after = 0 } }
    end
    if plan.before == nil then
        have.weapons[plan.name] = { ammo = plan.after, components = {}, tintIndex = 0 }
        return { { kind = "weapon", name = plan.name, delta = 1, after = 1 } }
    end
    have.weapons[plan.name].ammo = plan.after
    return {}
end

function Char.cart(have, cart, limits)
    limits = limits or {}
    local rows = {}
    local function add(list)
        for _, r in ipairs(list) do
            rows[#rows + 1] = r
        end
    end
    for _, it in ipairs(cart.items or {}) do
        local before = math.floor(tonumber(have.items[it.name]) or 0)
        local after = math.min(before + it.count, limits.maxCount or MAX_COUNT)
        if after ~= before then
            add(Char.apply(have, { kind = "item", name = it.name, before = before, after = after }))
        end
    end
    for _, w in ipairs(cart.weapons or {}) do
        local owned = have.weapons[w.name]
        local before = owned and (tonumber(owned.ammo) or 0) or nil
        local after = math.min((before or 0) + w.ammo, limits.maxAmmo or MAX_AMMO)
        if after ~= before then
            add(Char.apply(have, { kind = "weapon", name = w.name, before = before, after = after }))
        end
    end
    for _, m in ipairs(cart.money or {}) do
        local before = tonumber(have.accounts[m.name]) or 0
        add(Char.apply(have, { kind = "money", name = m.name, before = before, after = before + m.amount }))
    end
    return rows
end

local function coord(v, min, max)
    v = tonumber(v)
    if not v or v ~= v or v < min or v > max then
        return nil
    end
    return math.floor(v * 100 + 0.5) / 100
end

function Char.place(c)
    if type(c) ~= "table" then
        return nil
    end
    local x, y, z = coord(c.x, -20000, 20000), coord(c.y, -20000, 20000), coord(c.z, -500, 3000)
    if not x or not y or not z then
        return nil
    end
    return { x = x + 0.0, y = y + 0.0, z = z + 0.0, heading = (coord(c.heading or 0, -720, 720) or 0) + 0.0 }
end

return Char
