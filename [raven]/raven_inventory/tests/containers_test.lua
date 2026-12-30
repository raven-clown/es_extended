local world

function GetInvokingResource() return world.asker end
function TriggerEvent(name, ...) world.events[#world.events + 1] = { name, ... } end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function RegisterNUICallback(name, fn) world.nui[name] = fn end

local function start()
    world = { asker = "raven_vault", events = {}, page = {}, nui = {}, api = {}, kept = {}, carried = { money = 70 } }
    exports = setmetatable({}, { __call = function(_, name, fn) world.api[name] = fn end })
    Config = { Locale = { UI = { storage = "Storage" } } }
    StoreView = {
        apply = function(before, payload) return { list = payload.list or before and before.list } end,
    }
    Inv = {
        open = false,
        kind = "self",
        Find = function(name) return world.carried[name] or 0, world.carried[name] ~= nil end,
        Held = function(name) return world.carried[name] or 0 end,
        ForHooks = function(_, name) return name end,
        LabelOf = function(_, name) return "label " .. name end,
        FullList = function(target, list) world.kept[target] = list return list end,
        PatchList = function(target, list) world.kept[target] = list end,
        MoveList = function(from, to) world.kept[to], world.kept[from] = world.kept[from], nil end,
        StoreList = function(store) return store.list end,
        CanOpen = function() return not Inv.open end,
        Show = function(kind, message)
            Inv.open, Inv.kind = true, kind
            SendNUIMessage(message)
        end,
        Close = function()
            Inv.open = false
            Inv.ContainersClosed()
        end,
        Allowed = function(_, _, _, _, name) return name ~= "gold" end,
        Sound = function() end,
    }
    load_module("raven_inventory/client/containers.lua")
end

local function last()
    return world.page[#world.page]
end

local function event()
    return world.events[#world.events]
end

local function send(name, data)
    world.nui[name](data, function() end)
end

test("a_resource_from_before_opens_its_container_the_same_way", function()
    start()
    eq(world.api.openContainer({ id = "trunk:1", items = { { name = "bread" } }, title = "abc 1 / 2" }), true)
    local box = last().boxes[1]
    eq({ last().action, box.id, box.title, box.label, box.icon, box.all, box.info }, { "secondary", "trunk:1", "ABC 1 / 2", "Storage", "lucide:vault", false })
    eq(world.api.openContainer({ id = "trunk:2" }), false, "a window is open")
    world.api.refreshContainer("trunk:1", { { name = "water" } }, "abc 2 / 2")
    eq({ world.kept.sec, last() }, { { { name = "water" } }, { action = "title", slot = 1, title = "ABC 2 / 2" } })

    Inv.MoveContainer("put", "items", { box = "trunk:1", name = "bread" }, 3)
    eq(event(), { "raven_inventory:containerAction", "trunk:1", "put", "items", "bread", 3, { part = false } })
    Inv.Close()
    eq(event(), { "raven_inventory:containerClosed", "trunk:1" })
end)

test("the_second_one_stands_next_to_the_first_and_moves_up_when_that_closes", function()
    start()
    eq(world.api.openContainer({ id = "b", slot = 2 }), false, "nothing is open yet")
    world.api.openContainer({ id = "a", store = { list = { 1 } } })
    eq(world.api.openContainer({ id = "b", slot = 2, store = { list = { 2 } } }), true)
    eq({ last().action, last().slot, last().box.id, world.kept.sec2 }, { "box", 2, "b", { 2 } })

    Inv.MoveContainer("pass", "items", { box = "a", to = "b", part = true, name = "bread" }, 3)
    eq(event(), { "raven_inventory:containerAction", "a", "pass", "items", "bread", 3, { part = true, to = "b" } })
    local before = #world.events
    Inv.MoveContainer("pass", "items", { box = "a", to = "a", name = "bread" }, 3)
    Inv.MoveContainer("take", "items", { box = "c", name = "bread" }, 3)
    eq(#world.events, before)

    eq(world.api.dropContainer("a"), true)
    eq({ last(), world.kept.sec, world.kept.sec2 }, { { action = "unbox", slot = 1 }, { 2 } })
    world.api.patchContainer("b", { list = { 3 } })
    eq(world.kept.sec, { 3 })
    world.api.dropContainer("b")
    eq({ Inv.open, event() }, { false, { "raven_inventory:containerClosed", "b" } })
end)

test("another_resource_can_not_change_an_open_window", function()
    start()
    world.api.openContainer({ id = "a" })
    world.asker = "other"
    eq(world.api.openContainer({ id = "b", slot = 2 }), false)
    eq(world.api.openPicker({ id = "list" }), false)
end)

test("a_weapon_taken_out_is_the_one_that_was_clicked", function()
    start()
    world.api.openContainer({ id = "a" })
    Inv.MoveContainer("take", "weapon", { box = "a", name = "WEAPON_BAT", slot = 2, count = 14 }, 1)
    eq(event()[6], { slot = 2, ammo = 14 })
    Inv.MoveContainer("put", "weapon", { box = "a", name = "WEAPON_BAT", slot = 2, count = 14 }, 1)
    eq(event()[6], 1)
end)

test("moving_everything_leaves_out_what_the_hook_and_the_kind_refuse", function()
    start()
    world.api.openContainer({ id = "a", all = true })
    send("moveAll", { action = "take", box = "a", items = { { type = "items", name = "bread", count = 5 }, { type = "items", name = "gold", count = 1 }, { type = "custom", name = "vip" }, { type = "weapon", name = "WEAPON_BAT" }, "x" } })
    eq(event(), { "raven_inventory:containerAll", "a", "take", { { kind = "items", name = "bread", count = 5 }, { kind = "weapon", name = "WEAPON_BAT", count = 0 } } })
    local before = #world.events
    send("moveAll", { action = "take", box = "a", items = { { type = "items", name = "gold" } } })
    send("moveAll", { action = "wipe", box = "a", items = { { type = "items", name = "bread" } } })
    send("moveAll", { action = "pass", box = "a", to = "a", items = { { type = "items", name = "bread" } } })
    Inv.blocked = true
    send("moveAll", { action = "take", box = "a", items = { { type = "items", name = "bread" } } })
    eq(#world.events, before)
end)

test("the_list_shows_prices_with_what_the_player_has", function()
    start()
    world.api.openPicker({ id = "list", rows = { { id = "row:1" } }, new = { { key = "personal", price = { { kind = "accounts", name = "money", count = 100 }, { kind = "items", name = "wood", count = 2, keep = true } } } } })
    eq({ last().action, #last().boxes }, { "secondary", 0 })
    eq(last().picker.new[1].price, {
        { kind = "accounts", name = "money", label = "label money", count = 100, have = 70 },
        { kind = "items", name = "wood", label = "label wood", count = 2, keep = true, have = 0 },
    })
    send("panel", { id = "list", act = "pick", data = { index = 1, slot = 1 } })
    eq(event(), { "raven_inventory:containerPanel", "list", "pick", { index = 1, slot = 1 } })
    world.api.openContainer({ id = "a", slot = 1 })
    eq({ last().action, last().slot }, { "box", 1 })
    local before = #world.events
    send("panel", { id = "b", act = "people" })
    eq(#world.events, before)
    Inv.Close()
    eq({ world.events[before + 1], world.events[before + 2] }, { { "raven_inventory:containerClosed", "a" }, { "raven_inventory:containerClosed", "list" } })
end)

test("pages_and_changes_reach_the_side_they_belong_to", function()
    start()
    world.api.openContainer({ id = "a" })
    world.api.openContainer({ id = "b", slot = 2, info = { levels = { { capacity = 5, price = { { kind = "items", name = "wood", count = 1 } } } } } })
    eq(last().box.info.levels[1].price[1].label, "label wood")
    world.api.setContainerPage("b", "history", { rows = { { n = 1, kind = "items", name = "bread" } }, names = {} })
    eq({ last().slot, last().page, last().data.rows[1].label }, { 2, "history", "label bread" })
    world.api.setContainerInfo("a", { info = { name = "Loot" } })
    eq({ last().slot, last().info, last().slots }, { 1, { name = "Loot" }, false })
    local before = #world.page
    world.api.setContainerPage("c", "people", {})
    eq(#world.page, before)
end)
