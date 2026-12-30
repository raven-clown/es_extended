local world, page

local PIECES <const> = {
    can__0_5 = { base = "can", tier = 0, left = 5, max = 5 },
    can__0_2 = { base = "can", tier = 0, left = 2, max = 5 },
    can__0_0 = { base = "can", tier = 0, left = 0, max = 5 },
    vest__0_8 = { base = "vest", tier = 0, left = 8, max = 8, alone = true },
}

local function load(change)
    local nothing = function() end
    world = { asked = {}, used = {}, heard = {}, told = {}, sent = {}, inventory = {}, accounts = {}, works = {} }
    page = {}
    Config = {}
    GetConvar = function(_, default) return default end
    for _, file in ipairs({ "general", "accounts", "events", "items", "locale", "search", "weapons" }) do
        load_module(("raven_inventory/config/config.%s.lua"):format(file))
    end
    setmetatable(Config, { __index = function(_, key) return key:find("^Framework") and nothing or nil end })
    Config.FrameworkData = function() return { inventory = world.inventory, accounts = world.accounts } end
    Config.FrameworkLoaded = function() return true end
    Config.FrameworkItems = function() return { can = { "Can", 1 }, can__0_2 = { "Can", 1 }, can__0_5 = { "Can", 1 }, water = { "Water", 1 } } end
    Config.FrameworkPiece = function(name) return PIECES[name] end
    Config.FrameworkItemWorks = function(name) return world.works[name] or {} end
    Config.FrameworkWorkItem = function(name, how) world.asked[#world.asked + 1] = { name, how } end
    Config.FrameworkUseItem = function(name) world.used[#world.used + 1] = name end
    Config.FrameworkDropItem = function(_, name) world.used[#world.used + 1] = "drop " .. name end
    Config.FrameworkOnItemWorked = function(run) world.worked = run end
    Config.FrameworkOnPieces = function(run) world.pieces = run end
    RavenNotice = { new = function() return {} end }
    GetGameTimer = function() return 0 end
    PlaySoundFrontend = nothing
    RegisterNetEvent, AddEventHandler, RegisterCommand, RegisterKeyMapping = nothing, nothing, nothing, nothing
    RegisterNUICallback = function(name, run) page[name] = run end
    SendNUIMessage = function(message) world.sent[#world.sent + 1] = message end
    CreateThread, SetTimeout = nothing, nothing
    exports = setmetatable({}, { __call = nothing, __index = function() return {} end })
    load_module("raven_lib/adapters/hooks.lua")
    load_module("raven_lib/shared/domain/storeview.lua")
    load_module("raven_inventory/config/functions/config.functions.client.lua")
    Config.Hooks.Notify = function(text) world.told[#world.told + 1] = text end
    for _, name in ipairs({ "WillUse", "OnUse", "WillDrop", "OnDrop", "WillWork", "OnWork" }) do
        Config.Hooks[name] = function(...)
            world.heard[#world.heard + 1] = { name, ... }
            return true
        end
    end
    if change then
        change(Config)
    end
    load_module("raven_inventory/client/main.lua")
    Inv.Animate = nothing
    Inv.LoadShortcuts = nothing
end

local function ask(name, data)
    local answer
    page[name](data, function(value) answer = value end)
    return answer
end

local function act(action, name, more)
    local item = { name = name, type = "items" }
    for key, value in pairs(more or {}) do
        item[key] = value
    end
    ask("action", { action = action, item = item })
end

test("a_piece_goes_to_the_page_with_its_main_name_and_category", function()
    load(function(config) config.ItemCategory.can = "work" end)
    local list = Inv.BuildList({ inventory = { { name = "can__0_2", label = "Can", count = 3, limit = 9 }, { name = "bread", label = "Bread", count = 1, limit = 9 } } })
    eq({ list[1].base, list[1].category, list[1].count, list[1].limit, list[1].slot }, { "can", "work", 3 })
    eq({ list[2].base, list[2].limit }, { nil, 9 })
end)

test("pieces_that_do_not_stack_have_a_place_each_and_none_is_lost_on_the_way", function()
    load()
    local list = Inv.BuildList({ inventory = { { name = "vest__0_8", count = 3 } } })
    eq({ #list, list[1].slot, list[2].slot, list[3].slot }, { 3, nil, 2, 3 })
    list = Inv.BuildList({ inventory = { { name = "vest__0_8", count = 50 } } })
    local total = 0
    for _, entry in ipairs(list) do
        total = total + entry.count
    end
    eq({ #list, total }, { 20, 50 })
end)

test("the_main_name_uses_the_piece_with_the_least_left_and_never_an_empty_one_first", function()
    load()
    world.inventory = { { name = "can__0_5", count = 1 }, { name = "can__0_0", count = 1 }, { name = "can__0_2", count = 1 } }
    Inv.UseEntry({ name = "can", type = "items" })
    Inv.UseEntry({ name = "can__0_5", type = "items" })
    eq(world.used, { "can__0_2", "can__0_5" })
    eq(world.heard[1], { "WillUse", "items", "can", "can__0_2" })
    eq(world.heard[2], { "OnUse", "items", "can", "can__0_2" })
    world.inventory = {}
    Inv.UseEntry({ name = "can", type = "items" })
    eq(#world.used, 2)
end)

test("a_script_that_handles_the_item_itself_gets_the_main_name_and_the_piece", function()
    load()
    world.inventory = { { name = "can__0_2", count = 1 } }
    local got
    Inv.clientUse.can = function(...) got = { ... } return true end
    Inv.UseEntry({ name = "can__0_2", type = "items" })
    eq({ got, #world.used }, { { "can", "can__0_2" }, 0 })
end)

test("ordinary_items_are_used_as_before", function()
    load()
    world.inventory = { { name = "bread", count = 1 } }
    Inv.UseEntry({ name = "bread", type = "items" })
    eq(world.used, { "bread" })
    eq(world.heard[1], { "WillUse", "items", "bread" })
    act("drop", "bread", { amount = 1 })
    eq(world.heard[3], { "WillDrop", "items", "bread", 1 })
end)

test("a_drop_names_the_piece_to_the_server_and_the_main_name_to_the_hooks", function()
    load()
    act("drop", "can__0_2", { amount = 1 })
    eq({ world.used, world.heard[1], world.heard[2] }, { { "drop can__0_2" }, { "WillDrop", "items", "can", 1, "can__0_2" }, { "OnDrop", "items", "can", 1, "can__0_2" } })
end)

test("the_menu_gets_what_can_be_done_with_a_piece_and_whether_it_can_be_paid", function()
    load()
    world.inventory = { { name = "can__0_2", count = 1 }, { name = "can__0_0", count = 1 }, { name = "water", count = 1 } }
    world.accounts = { { name = "money", label = "Cash", money = 40 } }
    world.works.can__0_2 = {
        refill = { price = { { kind = "item", name = "water", count = 1 } }, left = 5, max = 5 },
        upgrade = { price = { { kind = "account", name = "money", count = 50 }, { kind = "item", name = "can", count = 2 } }, left = 7, max = 10 },
    }
    local works = ask("itemWorks", { name = "can__0_2" })
    eq({ works[1].how, works[1].ok, works[1].price[1].label, works[2].how, works[2].ok, #works }, { "refill", true, "Water", "upgrade", false, 2 })
    eq({ works[2].price[1].kind, works[2].price[1].have, works[2].price[2].have }, { "accounts", 40, 2 })
    eq(ask("itemWorks", { name = "water" }), {})
    eq(ask("itemWorks", {}), {})
end)

test("an_entry_that_is_off_is_neither_shown_nor_sent", function()
    load(function(config) config.ItemUses = { refill = false } end)
    world.inventory = { { name = "can__0_2", count = 1 } }
    world.works.can__0_2 = { refill = { price = {}, left = 5, max = 5 }, repair = { price = {}, left = 5, max = 5 } }
    eq(#ask("itemWorks", { name = "can__0_2" }), 1)
    act("refill", "can__0_2")
    act("repair", "can__0_2")
    eq(world.asked, { { "can__0_2", "repair" } })
    load(function(config) config.ItemUses = false end)
    world.works.can__0_2 = { repair = { price = {}, left = 5, max = 5 } }
    eq(ask("itemWorks", { name = "can__0_2" }), {})
end)

test("only_a_piece_the_player_has_is_sent_and_a_hook_can_refuse", function()
    load()
    act("refill", "can__0_2")
    world.inventory = { { name = "can__0_2", count = 1 }, { name = "water", count = 1 } }
    act("refill", "water")
    act("refill", "can")
    eq(world.asked, {})
    act("refill", "can__0_2")
    eq(world.asked, { { "can__0_2", "refill" } })
    eq(world.heard[1], { "WillWork", "can", "refill", "can__0_2" })
    Config.Hooks.WillWork = function() return false, "not here" end
    act("refill", "can__0_2")
    eq({ #world.asked, world.told }, { 1, { "not here" } })
end)

test("the_answer_of_the_server_becomes_a_text", function()
    load()
    world.worked("refill", true, 5, "can__0_5")
    world.worked("refill", false, "price")
    world.worked("refill", false, "something")
    world.worked("refill", false, "Ask the smith")
    local GAME = Config.Locale.GAME
    eq(world.told, { "Can refilled, 5 of 5 uses left", GAME.work_price, GAME.work_refused, "Ask the smith" })
    eq(world.heard, { { "OnWork", "can", "refill", 5, "can__0_5" } })
end)

test("a_new_list_of_pieces_sends_the_whole_bag_again", function()
    load()
    world.inventory = { { name = "can__0_2", label = "Can", count = 1 } }
    world.pieces()
    world.inventory = { { name = "can__0_5", label = "Can", count = 1 } }
    world.pieces()
    eq({ #world.sent[1].set, #world.sent[2].set, world.sent[2].del }, { 1, 1, { "items::can__0_2" } })
end)

test("without_an_adapter_for_pieces_every_item_is_an_ordinary_one", function()
    load(function(config)
        config.FrameworkPiece, config.FrameworkItemWorks = nil, nil
    end)
    world.inventory = { { name = "can__0_2", count = 2 } }
    local list = Inv.BuildList({ inventory = world.inventory })
    eq({ list[1].base, Inv.Held("can__0_2", "items"), Inv.Held("can", "items") }, { nil, 2, 0 })
    eq(ask("itemWorks", { name = "can__0_2" }), {})
end)
