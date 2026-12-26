local marked

local function weapon(call)
    marked = {}
    Config = { MaxAmmo = 250 }
    Core = {
        ToCount = function(value) return tonumber(value) end,
        MarkPlayerDirty = function(id) marked[#marked + 1] = id end,
    }
    ESX = {
        GetWeapon = function() return 1, { tints = { [2] = "Gold" } } end,
        GetWeaponComponent = function() return { label = "Scope", hash = 5 } end,
    }
    joaat = function(name) return name end
    GetPlayerPed = function() return 1 end
    SetPedAmmo = function() end
    GiveWeaponComponentToPed = function() end
    local row = { name = "WEAPON_PISTOL", ammo = 10, components = { "clip" }, tintIndex = 0 }
    local player = {
        source = 7, loadout = { row }, triggerEvent = function() end,
        getWeapon = function(name) if name == row.name then return 1, row end end,
        hasWeaponComponent = function(_, name) return name == "clip" end,
    }
    load_module("raven_core/server/classes/player/functions/" .. call[1] .. ".lua")(player, table.unpack(call, 2))
    return marked
end

test("what_changes_on_a_weapon_is_saved_soon", function()
    for _, call in ipairs({
        { "addWeaponAmmo", "WEAPON_PISTOL", 5 }, { "removeWeaponAmmo", "WEAPON_PISTOL", 5 }, { "setWeaponTint", "WEAPON_PISTOL", 2 },
        { "addWeaponComponent", "WEAPON_PISTOL", "scope" }, { "removeWeaponComponent", "WEAPON_PISTOL", "clip" },
    }) do
        eq({ call[1], weapon(call) }, { call[1], { 7 } })
    end
end)

test("what_changes_nothing_and_every_shot_is_not", function()
    for _, call in ipairs({
        { "addWeaponAmmo", "WEAPON_BAT", 5 }, { "setWeaponTint", "WEAPON_PISTOL", 9 }, { "addWeaponComponent", "WEAPON_PISTOL", "clip" },
        { "removeWeaponComponent", "WEAPON_PISTOL", "scope" }, { "updateWeaponAmmo", "WEAPON_PISTOL", 9 },
    }) do
        eq({ call[1], weapon(call) }, { call[1], {} })
    end
end)
