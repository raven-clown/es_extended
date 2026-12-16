local Cart = {}
AdminCart = Cart

Cart.MAX_LINES = 25
Cart.VTYPES = { car = true, boat = true, aircraft = true, heli = true }

local function whole(v, min, max)
    v = tonumber(v)
    if not v or v ~= v or v % 1 ~= 0 or v < min or v > max then
        return nil
    end
    return math.tointeger(v)
end

function Cart.parse(lines, catalog, limits)
    if type(lines) ~= "table" or #lines == 0 then
        return nil, "empty"
    end
    if #lines > Cart.MAX_LINES then
        return nil, "too_many"
    end
    local cart = { items = {}, weapons = {}, money = {}, vehicles = {} }
    local index = { item = {}, weapon = {}, money = {}, vehicle = {} }
    for _, line in ipairs(lines) do
        if type(line) ~= "table" or type(line.name) ~= "string" then
            return nil, "bad"
        end
        local kind = line.kind
        if kind == "item" then
            if not catalog.items[line.name] then
                return nil, "item"
            end
            local count = whole(line.count, 1, limits.items)
            if not count then
                return nil, "count"
            end
            local at = index.item[line.name]
            if at then
                at.count = at.count + count
                if at.count > limits.items then
                    return nil, "count"
                end
            else
                at = { name = line.name, count = count }
                index.item[line.name] = at
                cart.items[#cart.items + 1] = at
            end
        elseif kind == "weapon" then
            local name = line.name:upper()
            if not catalog.weapons[name] then
                return nil, "item"
            end
            local ammo = whole(line.ammo or 0, 0, limits.ammo)
            if not ammo then
                return nil, "count"
            end
            local at = index.weapon[name]
            if at then
                at.ammo = at.ammo + ammo
                if at.ammo > limits.ammo then
                    return nil, "count"
                end
            else
                at = { name = name, ammo = ammo }
                index.weapon[name] = at
                cart.weapons[#cart.weapons + 1] = at
            end
        elseif kind == "money" then
            if not catalog.accounts[line.name] then
                return nil, "account"
            end
            local amount = whole(line.amount, 1, limits.money)
            if not amount then
                return nil, "count"
            end
            local at = index.money[line.name]
            if at then
                at.amount = at.amount + amount
                if at.amount > limits.money then
                    return nil, "count"
                end
            else
                at = { name = line.name, amount = amount }
                index.money[line.name] = at
                cart.money[#cart.money + 1] = at
            end
        elseif kind == "vehicle" then
            local model = line.name:lower()
            if #model > 32 or not model:match("^[%w_]+$") then
                return nil, "model"
            end
            local days = whole(line.days or 0, 0, limits.days or 0)
            local count = whole(line.count or 1, 1, limits.vehicles or 0)
            if not days or not count then
                return nil, "count"
            end
            local key = model .. ":" .. days
            local at = index.vehicle[key]
            if at then
                at.count = at.count + count
                if at.count > limits.vehicles then
                    return nil, "count"
                end
            else
                at = { name = model, days = days, count = count, vtype = Cart.VTYPES[line.vtype] and line.vtype or "car" }
                index.vehicle[key] = at
                cart.vehicles[#cart.vehicles + 1] = at
            end
        else
            return nil, "bad"
        end
    end
    return cart
end

function Cart.perms(cart)
    local out = {}
    if #cart.items > 0 then
        out[#out + 1] = "items.give"
    end
    if #cart.weapons > 0 then
        out[#out + 1] = "weapons.give"
    end
    if #cart.money > 0 then
        out[#out + 1] = "money.edit"
    end
    if #cart.vehicles > 0 then
        out[#out + 1] = "vehicle.give"
    end
    return out
end

function Cart.targets(p, maxList, maxRadius)
    if type(p) ~= "table" then
        return nil, "bad"
    end
    if p.target == "one" and type(p.license) == "string" then
        if p.identifier == nil or p.identifier == "" then
            return { mode = "one", license = p.license }
        end
        if type(p.identifier) ~= "string" or #p.identifier > 80 then
            return nil, "bad"
        end
        return { mode = "one", license = p.license, identifier = p.identifier }
    end
    if p.target == "all" then
        return { mode = "all" }
    end
    if p.target == "near" and maxRadius then
        local radius = whole(p.radius, 1, maxRadius)
        if not radius then
            return nil, "bad"
        end
        return { mode = "near", radius = radius }
    end
    local rawIds = type(p.ids) == "table" and p.ids or {}
    local rawLicenses = type(p.licenses) == "table" and p.licenses or {}
    if p.target == "list" and (#rawIds > 0 or #rawLicenses > 0) then
        local ids, seen = {}, {}
        for _, v in ipairs(rawIds) do
            local id = whole(v, 1, 65535)
            if not id then
                return nil, "bad"
            end
            if not seen[id] then
                seen[id] = true
                ids[#ids + 1] = id
            end
        end
        local licenses = {}
        for _, v in ipairs(rawLicenses) do
            if type(v) ~= "string" or v == "" or #v > 80 then
                return nil, "bad"
            end
            if not seen[v] then
                seen[v] = true
                licenses[#licenses + 1] = v
            end
        end
        if #ids + #licenses > maxList then
            return nil, "too_many"
        end
        return { mode = "list", ids = ids, licenses = #licenses > 0 and licenses or nil }
    end
    return nil, "bad"
end

function Cart.summary(cart)
    local out = {}
    for _, it in ipairs(cart.items) do
        out[#out + 1] = ("%s x%d"):format(it.name, it.count)
    end
    for _, w in ipairs(cart.weapons) do
        out[#out + 1] = ("%s (%d ammo)"):format(w.name, w.ammo)
    end
    for _, m in ipairs(cart.money) do
        out[#out + 1] = ("%s %d"):format(m.name, m.amount)
    end
    for _, v in ipairs(cart.vehicles or {}) do
        out[#out + 1] = ("%s x%d %s"):format(v.name, v.count, v.days > 0 and (v.days .. " days") or "permanent")
    end
    return table.concat(out, "\n")
end

return Cart
