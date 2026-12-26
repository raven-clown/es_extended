local net, saved, toClient, heard, timers, answer, canceled, handlers

local function copy(t)
    local out = {}
    for k, v in pairs(t) do
        out[k] = v
    end
    return out
end

local function boot(edit)
    net, saved, toClient, heard, timers, handlers = {}, {}, {}, {}, {}, {}
    answer, canceled = 1, false
    edit = edit or {}
    edit.Time = 600
    Config = { Skin = { Enabled = true, Edit = edit, Verify = { Enabled = false }, Commands = {}, Outfits = {}, ClientOutfits = "clothes" } }
    load_module("raven_core/config/compat.lua")
    ESX = { Players = {}, RegisterServerCallback = function() end, RegisterUsableItem = function() end }
    joaat = function() return 1 end
    load_module("raven_core/shared/modules/skin.lua")

    Core = {
        Limit = function() return true end,
        Flag = function() end,
        RegisterPlayerMethod = function() end,
        MeetsRequirement = function() return true end,
    }
    exports = setmetatable({}, { __call = function(self, name, fn) rawset(self, name, fn) end })
    AddStateBagChangeHandler = function() end
    --@ The loop that ends old sessions stops at its first Wait
    CreateThread = function(fn) coroutine.wrap(fn)() end
    Wait = function() coroutine.yield() end
    SetTimeout = function(_, fn) timers[#timers + 1] = fn end
    GetGameTimer = function() return 1000000 end
    GetPlayerPed = function() return 0 end
    Player = function() return { state = { set = function() end } } end
    local function write(params)
        if type(answer) == "string" then
            error(answer, 0)
        end
        saved[#saved + 1] = copy(params[1])
        return answer
    end
    MySQL = {
        update = setmetatable({ await = function(_, params) return write(params) end }, { __call = function(_, _, params) write(params) end }),
    }
    json = { encode = function(t) return copy(t) end }
    TriggerClientEvent = function(name, playerId, ...) toClient[#toClient + 1] = { name, playerId, ... } end
    TriggerEvent = function(name, ...)
        heard[#heard + 1] = { name, ... }
        canceled = false
        if handlers[name] then
            handlers[name](...)
        end
    end
    CancelEvent = function() canceled = true end
    WasEventCanceled = function() return canceled end
    RegisterNetEvent = function(name, fn) net[name] = fn end
    AddEventHandler = function() end
    TranslateCap = function(s) return s end
    load_module("raven_core/server/modules/skin.lua")
end

local function join(skin)
    local xPlayer = { source = 3, identifier = "char1:a", inventory = {} }
    ESX.Players[3] = xPlayer
    Core.InitPlayerSkin(xPlayer, skin)
    return xPlayer
end

local DRESSED <const> = { sex = 0, tshirt_1 = 15, torso_1 = 15, face = 4, mask_1 = 0 }

local function send(event, ...)
    source = 3
    net[event](...)
    source = nil
end

test("a_session_without_submit_takes_nothing_from_the_client", function()
    boot()
    join(DRESSED)
    Core.OpenSkinSession(3, { keys = "clothes", submit = false })
    send("esx:skin:submit", { mask_1 = 12, torso_1 = 200 })
    send("esx_skin:save", { mask_1 = 12, torso_1 = 200 })
    eq(Core.GetPlayerSkin(3).mask_1, 0)
    eq(Core.GetPlayerSkin(3).torso_1, 15)
    eq(#saved, 0)
    eq(Core.IsSkinSessionOpen(3), true)
end)

test("a_session_without_submit_never_opens_the_built_in_editor", function()
    boot()
    join(DRESSED)
    Core.OpenSkinSession(3, { keys = "clothes", submit = false, menu = true })
    eq(toClient[#toClient], { "esx:skin:session", 3, true, "clothes", false })
    send("esx:skin:request", true)
    eq(toClient[#toClient], { "esx:skin:session", 3, true, "clothes", false })
end)

test("other_sessions_still_take_it", function()
    boot()
    join(DRESSED)
    Core.OpenSkinSession(3, { keys = "clothes" })
    send("esx:skin:submit", { mask_1 = 12 })
    eq(Core.GetPlayerSkin(3).mask_1, 12)
    eq(#saved, 1)
end)

test("the_server_can_still_save_while_such_a_session_is_open", function()
    boot()
    join(DRESSED)
    Core.OpenSkinSession(3, { keys = "clothes", submit = false })
    eq(Core.SetPlayerSkin(3, { mask_1 = 12 }, false, true), true)
    eq(Core.GetPlayerSkin(3).mask_1, 12)
    eq(#saved, 0)
end)

local function opened()
    for _, call in ipairs(toClient) do
        if call[1] == "esx:skin:session" and call[3] == true then
            return call[5]
        end
    end
end

test("a_new_character_gets_the_built_in_editor", function()
    boot()
    join(nil)
    timers[1]()
    eq(opened(), true)
end)

test("another_resource_can_take_a_new_character_over", function()
    boot()
    handlers["esx:skin:newCharacter"] = function(playerId)
        eq(playerId, 3)
        CancelEvent()
    end
    join(nil)
    timers[1]()
    eq(opened(), nil)
    eq(Core.IsSkinSessionOpen(3), false)
end)

test("nobody_is_asked_for_a_known_character", function()
    boot()
    join(DRESSED)
    eq(#timers, 0)
end)

test("saving_the_skin_answers_whether_it_worked", function()
    boot()
    join(DRESSED)
    Core.SetPlayerSkin(3, { mask_1 = 7 }, false, true)
    local got
    Core.SavePlayerSkin(3, function(ok) got = ok end)
    eq(got, true)
    eq(saved[1].mask_1, 7)
    answer = "the database is away"
    Core.SavePlayerSkin(3, function(ok) got = ok end)
    eq(got, false)
    answer = 1
    got = nil
    Core.SavePlayerSkin(99, function(ok) got = ok end)
    eq(got, false)
end)

test("other_scripts_hear_what_the_client_put_on", function()
    boot()
    join(DRESSED)
    send("esx:skin:outfit", { mask_1 = 12, torso_1 = 15, face = 9 })
    local last = heard[#heard]
    eq({ last[1], last[2], last[3], last[4] == nil, last[5] }, { "esx:skin:changed", 3, "clientOutfit", true, { mask_1 = 12 } })
end)
