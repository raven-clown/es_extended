ESX = {}
GlobalState = {}
local handlers = {}
exports = setmetatable({}, { __call = function() end })
AddEventHandler = function(name, fn) handlers[name] = fn end
local invoking = "raven_expire"
GetInvokingResource = function() return invoking end

load_module("raven_core/server/modules/itemrules.lua")

test("unset_allows_all", function()
    eq(ESX.ItemAllowed("item", "bread", "give"), true)
    eq(ESX.ItemAllowed("item", "bread", "drop"), true)
    eq(ESX.ItemAllowed("item", "bread", "store", false), true)
end)

test("give_false_blocks_give", function()
    ESX.SetItemRules("item", "card_vip", { give = false })
    eq(ESX.ItemAllowed("item", "card_vip", "give"), false)
    eq(ESX.ItemAllowed("item", "card_vip", "drop"), true)
end)

test("store_personal_allows_personal_only", function()
    ESX.SetItemRules("item", "card_vip", { give = false, drop = false, store = "personal" })
    eq(ESX.ItemAllowed("item", "card_vip", "store", true), true)
    eq(ESX.ItemAllowed("item", "card_vip", "store", false), false)
    eq(ESX.ItemAllowed("item", "card_vip", "store"), false)
end)

test("store_none_blocks_all", function()
    ESX.SetItemRules("item", "food_event", { store = "none" })
    eq(ESX.ItemAllowed("item", "food_event", "store", true), false)
    eq(ESX.ItemAllowed("item", "food_event", "store", false), false)
end)

test("weapon_names_case_insensitive", function()
    ESX.SetItemRules("weapon", "weapon_bottle_lv1", { give = false, store = "none" })
    eq(ESX.ItemAllowed("weapon", "WEAPON_BOTTLE_LV1", "give"), false)
    eq(ESX.GetItemRules("weapon", "Weapon_Bottle_Lv1").store, "none")
end)

test("nil_clears", function()
    ESX.SetItemRules("item", "card_vip", nil)
    eq(ESX.GetItemRules("item", "card_vip"), nil)
    eq(ESX.ItemAllowed("item", "card_vip", "give"), true)
end)

test("state_mirrors_globalstate", function()
    ESX.SetItemRules("item", "card_x2", { give = false })
    eq(GlobalState["esx:itemRules"].item.card_x2.give, false)
end)

test("resource_stop_keeps_rules", function()
    invoking = "raven_expire"
    ESX.SetItemRules("item", "card_x2", { give = false })
    if handlers.onResourceStop then
        handlers.onResourceStop("raven_expire")
    end
    eq(ESX.GetItemRules("item", "card_x2").give, false)
    eq(ESX.ItemAllowed("item", "card_x2", "give"), false)
end)

test("clear_removes_only_callers_rules", function()
    invoking = "other_res"
    ESX.SetItemRules("item", "token", { drop = false })
    invoking = "raven_expire"
    ESX.SetItemRules("item", "card_x2", { give = false })
    eq(ESX.ClearItemRules() >= 1, true)
    eq(ESX.GetItemRules("item", "card_x2"), nil)
    eq(ESX.GetItemRules("item", "token").drop, false)
    eq(GlobalState["esx:itemRules"].item.card_x2, nil)
end)

test("core_rules_belong_to_the_core_not_es_extended", function()
    GetCurrentResourceName = function() return "raven_core" end
    invoking = nil
    ESX.SetItemRules("item", "core_badge", { give = false })
    invoking = "es_extended"
    eq(ESX.ClearItemRules(), 0)
    eq(ESX.GetItemRules("item", "core_badge").give, false)
    invoking = nil
    eq(ESX.ClearItemRules(), 1)
    eq(ESX.GetItemRules("item", "core_badge"), nil)
    invoking = "raven_expire"
end)

test("bad_input_rejected", function()
    eq(ESX.SetItemRules("thing", "x", {}), false)
    eq(ESX.SetItemRules("item", "", {}), false)
    eq(ESX.SetItemRules("item", "x", { store = "maybe" }), false)
end)
