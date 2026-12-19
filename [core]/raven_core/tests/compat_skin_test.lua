local net, flags, saved, toClient, changed, now

vector3 = function(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, {
        __sub = function(a, b) return vector3(a.x - b.x, a.y - b.y, a.z - b.z) end,
        __len = function(a) return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z) end,
    })
end

local function copy(t)
    local out = {}
    for k, v in pairs(t) do
        out[k] = v
    end
    return out
end

local function boot(compat, zones)
    net, flags, saved, toClient, changed, now = {}, {}, {}, {}, {}, 1000000
    Config = {
        Skin = {
            Enabled = true,
            Edit = { Time = 600, NewCharacter = false, Zones = zones or {} },
            Verify = { Enabled = false },
            Commands = {},
            Outfits = {},
        },
    }
    load_module("raven_core/config/compat.lua")

    for key, value in pairs(compat or {}) do
        Config.Compat[key] = value
    end

    ESX = { Players = {}, RegisterServerCallback = function() end, RegisterUsableItem = function() end }
    joaat = function() return 1 end
    load_module("raven_core/shared/modules/skin.lua")

    Core = {
        Limit = function() return true end,
        Flag = function(playerId, reason, detail) flags[#flags + 1] = { playerId, reason, detail } end,
        RegisterPlayerMethod = function() end,
        MeetsRequirement = function() return true end,
    }
    exports = function() end
    AddStateBagChangeHandler = function() end
    CreateThread = function() end
    SetTimeout = function() end
    GetGameTimer = function() return now end
    GetPlayerPed = function() return 1 end
    GetEntityCoords = function() return vector3(0, 0, 0) end
    Player = function() return { state = { set = function() end } } end
    MySQL = { update = function(_, params) saved[#saved + 1] = copy(params[1]) end }
    json = { encode = function(t) return t end }
    TriggerClientEvent = function(name, playerId, ...) toClient[#toClient + 1] = { name, playerId, ... } end
    TriggerEvent = function(name, ...) changed[#changed + 1] = { name, ... } end
    RegisterNetEvent = function(name, fn) net[name] = fn end
    AddEventHandler = function() end
    TranslateCap = function(s) return s end

    load_module("raven_core/server/modules/skin.lua")

    local xPlayer = { source = 3, identifier = "char1:a", inventory = {} }
    ESX.Players[3] = xPlayer
    Core.InitPlayerSkin(xPlayer, { sex = 0, tshirt_1 = 15, torso_1 = 15, face = 4, hair_1 = 2, mask_1 = 0, glasses_1 = -1 })
    toClient, changed = {}, {}
end

local function send(event, skin)
    source = 3
    net[event](skin)
    source = nil
end

local function sessionClosed()
    for _, call in ipairs(toClient) do
        if call[1] == "esx:skin:session" and call[3] == false then
            return true
        end
    end
    return false
end

test("legacy_save_without_session_is_refused_and_flagged", function()
    boot()
    send("esx_skin:save", { mask_1 = 12, face = 9 })
    eq(#flags, 1)
    eq(flags[1][1], 3)
    eq(flags[1][2], "skinSubmit")
    eq(#saved, 0)
    eq(sessionClosed(), true)
    eq(Core.GetPlayerSkin(3).mask_1, 0)
    eq(Core.GetPlayerSkin(3).face, 4)
end)

test("legacy_save_soon_after_a_closed_session_is_refused_without_a_flag", function()
    boot()
    Core.OpenSkinSession(3, { keys = "clothes" })
    Core.CloseSkinSession(3)
    now = now + 30000
    send("esx_skin:save", { mask_1 = 12 })
    eq(#flags, 0)
    eq(#saved, 0)
    eq(Core.GetPlayerSkin(3).mask_1, 0)
end)

test("legacy_save_inside_an_edit_zone_uses_the_zone_keys", function()
    boot(nil, { { coords = vector3(0, 0, 0), radius = 5.0, keys = "face" } })
    send("esx_skin:save", { mask_1 = 12, face = 9 })
    eq(#flags, 0)
    eq(Core.GetPlayerSkin(3).face, 9)
    eq(Core.GetPlayerSkin(3).mask_1, 0)
end)

test("new_submit_without_session_is_still_flagged_when_the_switch_is_on", function()
    boot({ LegacySkinSave = true })
    send("esx:skin:submit", { mask_1 = 12 })
    eq(#flags, 1)
    eq(flags[1][2], "skinSubmit")
    eq(Core.GetPlayerSkin(3).mask_1, 0)
end)

test("switch_on_saves_clothes_and_accessories_only_and_never_flags", function()
    boot({ LegacySkinSave = true })
    send("esx_skin:save", { mask_1 = 12, mask_2 = 1, glasses_1 = 5, watches_1 = 3, torso_1 = 20, face = 9, hair_1 = 30, sex = 1, model = "a_c_husky", junk = 4 })
    eq(#flags, 0)
    local skin = Core.GetPlayerSkin(3)
    eq(skin.mask_1, 12)
    eq(skin.mask_2, 1)
    eq(skin.glasses_1, 5)
    eq(skin.watches_1, 3)
    eq(skin.torso_1, 20)
    eq(skin.face, 4)
    eq(skin.hair_1, 2)
    eq(skin.sex, 0)
    eq(skin.model, nil)
    eq(skin.junk, nil)
    eq(#saved, 1)
    eq(saved[1].mask_1, 12)
    eq(sessionClosed(), false)
    eq(changed[#changed], { "esx:skin:changed", 3, "skin" })
end)

test("switch_on_with_only_face_keys_changes_nothing_and_never_flags", function()
    boot({ LegacySkinSave = true })
    send("esx_skin:save", { face = 9, hair_1 = 30 })
    eq(#flags, 0)
    eq(#saved, 0)
    eq(Core.GetPlayerSkin(3).face, 4)
end)

test("switch_on_keeps_an_open_session_in_charge", function()
    boot({ LegacySkinSave = true })
    Core.OpenSkinSession(3, { keys = "face" })
    send("esx_skin:save", { face = 9, mask_1 = 12 })
    eq(#flags, 0)
    eq(Core.GetPlayerSkin(3).face, 9)
    eq(Core.GetPlayerSkin(3).mask_1, 0)
end)
