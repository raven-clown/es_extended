local Claims = load_module("[core]/raven_garage/server/vault_route.lua")

local function vault(capacity, weaponSlots)
    local v = { items = {}, weapons = {}, accounts = {}, used = 0, wslots = weaponSlots or 99 }
    function v.add(kind, name, amount, extra)
        if kind == "items" then
            if v.used + amount > capacity then return false end
            v.used = v.used + amount
            v.items[name] = (v.items[name] or 0) + amount
            return true
        end
        if kind == "weapon" then
            if v.wslots < 1 then return false end
            v.wslots = v.wslots - 1
            v.weapons[name] = (v.weapons[name] or 0) + 1
            return true
        end
        v.accounts[name] = (v.accounts[name] or 0) + amount
        return true
    end
    return v
end

test("split_all_fit", function()
    local v = vault(100)
    local left = Claims.route({ items = { bread = 8, water = 2 }, accounts = { black_money = 500 }, weapons = {} }, v.add)
    eq(left, { items = {}, accounts = {}, weapons = {} })
    eq(v.items, { bread = 8, water = 2 })
    eq(v.accounts, { black_money = 500 })
end)

test("split_overflow_to_claims", function()
    local v = vault(5)
    local left = Claims.route({ items = { bread = 8 }, accounts = {}, weapons = {} }, v.add)
    eq(v.items.bread, 5)
    eq(left.items, { bread = 3 })
end)

test("split_weapons_each_counted", function()
    local v = vault(0, 1)
    local w1 = { ammo = 10, tint = 0, components = {} }
    local w2 = { ammo = 20, tint = 1, components = { "clip" } }
    local left = Claims.route({ items = {}, accounts = {}, weapons = { WEAPON_PISTOL = { w1, w2 } } }, v.add)
    eq(v.weapons.WEAPON_PISTOL, 1)
    eq(left.weapons, { WEAPON_PISTOL = { w2 } })
end)

test("route_refusing_everything_keeps_all", function()
    local left = Claims.route({ items = { bread = 3 }, accounts = { money = 9 }, weapons = {} }, function() return false end)
    eq(left, { items = { bread = 3 }, accounts = { money = 9 }, weapons = {} })
end)

test("count_contents", function()
    eq(Claims.count({ items = { a = 2, b = 3 }, accounts = { m = 100 }, weapons = { W = { {}, {} } } }), 8)
    eq(Claims.count(nil), 0)
end)
