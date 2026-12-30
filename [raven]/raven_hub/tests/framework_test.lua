--@ What config.framework.client.lua makes of a player of the core, and how a message is shown

local data, sent

function GetPlayerName() return "someone" end
function PlayerId() return 0 end
function TriggerEvent(...) sent = { ... } end

exports = { raven_core = {
    getSharedObject = function()
        return {
            IsPlayerLoaded = function() return true end, GetPlayerData = function() return data end,
            GetWeaponLabel = function(name) return name == "WEAPON_BAT" and "Bat" or error("no such weapon") end,
        }
    end,
    GetItemInfo = function(_, name) return name == "bread" and "Bread" or nil end,
} }
Config = {}
load_module("raven_hub/config/functions/config.framework.client.lua")
load_module("raven_hub/config/config.events.lua")
load_module("raven_hub/config/functions/config.functions.client.lua")

test("who the player is, whatever the core knows about them", function()
    data = { name = "Anna Berg", job = { name = "police", label = "Police", grade = 2, grade_label = "Officer" } }
    eq(Config.FrameworkMe(), { name = "Anna Berg", job = "police", grade = 2, label = "Police", rank = "Officer" })
    data = { firstName = "Anna", lastName = "Berg", job = { name = "police", grade = "1" } }
    eq(Config.FrameworkMe(), { name = "Anna Berg", job = "police", grade = 1, label = "police" })
    data = {}
    eq(Config.FrameworkMe(), { name = "someone", grade = 0 })
end)

test("names of rewards are the ones players read", function()
    data = { accounts = { { name = "bank", label = "Bank" }, { name = "odd" } } }
    local out = {}
    for i, name in ipairs({ "bread", "weapon_bat", "WEAPON_GONE", "bank", "odd", "nothing" }) do
        out[i] = Config.FrameworkLabel(name)
    end
    eq(out, { "Bread", "Bat", "WEAPON_GONE", "Bank", "odd", "nothing" })
    eq(Config.FrameworkLabel(nil), "nil")
end)

test("a message looks as Config.Notify says, or is not shown", function()
    Config.Notify = { default = { duration = 5000 }, marked = false, refused = { duration = 1, title = "City" } }
    Config.Hooks.Notify("Hi", "info")
    eq(sent, { "esx:showNotification", "Hi", "info", 5000 })
    Config.Hooks.Notify("No", "error", "refused")
    eq(sent, { "esx:showNotification", "No", "error", 1, "City" })
    sent = nil
    Config.Hooks.Notify("Marked", "info", "marked")
    eq(sent, nil)
end)
