local Box = {}
AdminBox = Box

Box.MAX_WEAPONS = 10

local function whole(v, min, max)
    v = tonumber(v)
    if not v or v ~= v or v % 1 ~= 0 or v < min or v > max then
        return nil
    end
    return math.tointeger(v)
end

function Box.line(p, catalog, limits)
    if type(p) ~= "table" or type(p.name) ~= "string" then
        return nil, "bad"
    end
    if p.kind == "item" then
        if not catalog.items[p.name] then
            return nil, "item"
        end
        local n = whole(p.amount, 1, limits.items)
        if not n then
            return nil, "count"
        end
        return { kind = "items", name = p.name, amount = n }
    elseif p.kind == "weapon" then
        local name = p.name:upper()
        if not catalog.weapons[name] then
            return nil, "item"
        end
        local n = whole(p.amount, 1, Box.MAX_WEAPONS)
        if not n then
            return nil, "count"
        end
        return { kind = "weapon", name = name, amount = n }
    elseif p.kind == "money" then
        if not catalog.accounts[p.name] then
            return nil, "account"
        end
        local n = whole(p.amount, 1, limits.money)
        if not n then
            return nil, "count"
        end
        return { kind = "accounts", name = p.name, amount = n }
    end
    return nil, "bad"
end

function Box.amount(data, kind, name)
    if type(data) ~= "table" then
        return 0
    end
    if kind == "weapon" then
        local list = data.weapons and data.weapons[name]
        return type(list) == "table" and #list or 0
    end
    local bag = data[kind]
    return type(bag) == "table" and tonumber(bag[name]) or 0
end

local function cap(kind, limits)
    if kind == "items" then
        return limits.items
    elseif kind == "accounts" then
        return limits.money
    end
    return Box.MAX_WEAPONS
end

function Box.change(p, catalog, limits, current)
    if type(p) ~= "table" then
        return nil, "bad"
    end
    local base, err = Box.line({ kind = p.kind, name = p.name, amount = 1 }, catalog, limits)
    if not base then
        return nil, err
    end
    current = math.max(0, math.tointeger(tonumber(current) or 0) or 0)
    local amount
    if p.op == "add" then
        local line, lerr = Box.line(p, catalog, limits)
        if not line then
            return nil, lerr
        end
        return { op = "add", kind = line.kind, name = line.name, amount = line.amount }
    elseif p.op == "remove" then
        amount = whole(p.amount, 1, current)
        if not amount then
            return nil, "count"
        end
        return { op = "remove", kind = base.kind, name = base.name, amount = amount }
    elseif p.op == "set" then
        local target = whole(p.amount, 0, current + cap(base.kind, limits))
        if not target then
            return nil, "count"
        end
        if target == current then
            return nil, "same"
        end
        if target > current then
            return { op = "add", kind = base.kind, name = base.name, amount = target - current }
        end
        return { op = "remove", kind = base.kind, name = base.name, amount = current - target }
    end
    return nil, "bad"
end

function Box.rows(data, itemLabels, accountLabels, weaponLabel)
    local out = { items = {}, accounts = {}, weapons = {} }
    if type(data) ~= "table" then
        return out
    end
    for name, count in pairs(data.items or {}) do
        out.items[#out.items + 1] = { name = name, label = itemLabels[name] or name, count = count }
    end
    for name, money in pairs(data.accounts or {}) do
        out.accounts[#out.accounts + 1] = { name = name, label = accountLabels[name] or name, money = money }
    end
    for name, list in pairs(data.weapons or {}) do
        if type(list) == "table" and #list > 0 then
            out.weapons[#out.weapons + 1] = { name = name, label = weaponLabel(name), count = #list, ammo = tonumber(list[1].ammo) or 0 }
        end
    end
    local byLabel = function(a, b)
        if a.label ~= b.label then
            return a.label < b.label
        end
        return a.name < b.name
    end
    table.sort(out.items, byLabel)
    table.sort(out.accounts, byLabel)
    table.sort(out.weapons, byLabel)
    return out
end

return Box
