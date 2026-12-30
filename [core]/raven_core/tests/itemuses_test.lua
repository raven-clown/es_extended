local host = load_module("raven_core/tests/itemuses_host.lua")

local ITEMS <const> = {
    can = { "Watering can", 2 },
    vest = { "Vest", 5 },
    bread = { "Bread", 1, 5 },
    cloth = { "Cloth", 1 },
    iron = { "Iron", 1 },
    old_can = { "Old can", 2 },
    old_can_1 = { "Old can", 2 },
    old_can_2 = { "Old can", 2 },
}

local function can(extra)
    local entry = { uses = 5, refill = { price = { { item = "bread", count = 1 } } } }

    for key, value in pairs(extra or {}) do
        entry[key] = value
    end

    return { can = entry }
end

local function vest(extra)
    local entry = {
        uses = 8, carry = 1, ending = "broken",
        repair = { price = { { item = "cloth", count = 2 }, { account = "money", count = 100 } } },
        upgrades = { { uses = 16, label = "Heavy vest", price = { { item = "iron", count = 3 }, { account = "money", count = 500 } } } },
    }

    for key, value in pairs(extra or {}) do
        entry[key] = value
    end

    return { vest = entry }
end

local function boot(uses, more)
    local options = { items = {}, uses = uses }

    for name, item in pairs(ITEMS) do
        options.items[name] = item
    end

    for key, value in pairs(more or {}) do
        options[key] = value
    end

    host.boot(options)
end

local function works(id, name, how, options)
    return Core.WorkItem(id, name, how, options)
end

--@ An item that is not set up

test("without_an_entry_the_functions_are_the_old_ones_and_do_the_same", function()
    for _, uses in ipairs({ {}, can() }) do
        boot(uses)
        local p = host.join(1, { bread = 2 })
        eq({ p.addInventoryItem("bread", 3, "shop") }, { true })
        eq({ p.addInventoryItem("bread", 1) }, { false, "limit" })
        eq({ p.addInventoryItem("bread", 1, "refund", true) }, { true })
        eq({ p.addInventoryItem("nope", 1) }, { false, "invalid" })
        eq(p.getInventoryItem("bread") == p.inventory.bread, true)
        eq(p.getInventoryItem("nope"), nil)
        eq(p.hasItem("bread", 6), true)
        eq(p.canCarryItem("bread", 1), false)
        eq({ p.removeInventoryItem("bread", 7) }, { false })
        eq({ p.removeInventoryItem("bread", 6) }, { true })
        eq(host.bag(p), {})
        eq(p.weight, 0)
        eq(host.sent[1], { "esx:inventorySync", 1, { 1, "bread", 5 } })
        eq(host.events[1], { "esx:playerDataChanged", 1, "items", "bread" })
        eq(host.events[2], { "esx:onAddInventoryItem", 1, "bread", 5 })
        eq(exports ~= nil and host.exports.getItemCount(1, "bread"), 0)
    end
end)

test("without_an_entry_nothing_is_written_said_or_sent", function()
    boot({ can = { enabled = false, uses = 5 } })
    eq(host.history, {})
    eq(host.said, {})
    eq(Core.ItemCatalogUses, nil)
    eq(ESX.Items.can__0_5, nil)
    local plain = Core.ItemCatalogVersion
    boot(nil)
    eq(Core.ItemCatalogVersion, plain)
end)

test("a_missing_table_says_nothing_until_it_is_needed", function()
    boot({}, { broken = true })
    eq(host.said, {})
    boot(can(), { broken = true })
    eq(#host.said >= 1, true)
    local p = host.join(1, {})
    eq({ p.addInventoryItem("can", 1) }, { true })
    eq(host.bag(p), { can__0_5 = 1 })
end)

--@ The main name

test("giving_the_main_name_gives_a_full_one", function()
    boot(can())
    local p = host.join(1, {})
    eq({ p.addInventoryItem("can", 2, "shop") }, { true })
    eq(host.bag(p), { can__0_5 = 2 })
    eq(p.weight, 4)
    eq(p.inventory.can__0_5.label, "Watering can")
end)

test("asking_for_the_main_name_counts_all_pieces", function()
    boot(can())
    local p = host.join(1, { can__0_5 = 1, can__0_2 = 2, can__0_0 = 1, bread = 1 })
    eq(p.getInventoryItem("can").count, 4)
    eq(p.getInventoryItem("can__0_2").count, 2)
    eq(p.getInventoryItem("can__0_4").count, 0)
    eq(p.hasItem("can", 4), true)
    eq(p.hasItem("can", 5), false)
    eq(host.exports.getItemCount(1, "can"), 4)
    eq(host.exports.getItemCounts(1, { "can", "bread", "can__0_0" }), { can = 4, bread = 1, can__0_0 = 1 })
    eq(host.exports.getItemCounts(1), { can__0_5 = 1, can__0_2 = 2, can__0_0 = 1, bread = 1 })
    eq(host.exports.getFields(1, { "itemTotals" }), { itemTotals = { can = 4 } })
    eq(Core.MeetsRequirement(p, { items = { can = 4 } }), true)
    eq({ Core.MeetsRequirement(p, { items = { can = 5 } }) }, { false, "item" })
end)

test("taking_the_main_name_takes_the_one_with_the_least_left", function()
    boot(can())
    local p = host.join(1, { can__0_5 = 1, can__0_2 = 2, can__0_1 = 1 })
    eq({ p.removeInventoryItem("can", 2, "craft") }, { true })
    eq(host.bag(p), { can__0_5 = 1, can__0_2 = 1 })
    eq({ p.removeInventoryItem("can", 3) }, { false })
    eq(host.bag(p), { can__0_5 = 1, can__0_2 = 1 })
    eq(p.weight, host.weighs(p))
end)

test("taking_the_main_name_can_start_with_the_most", function()
    boot(can({ first = "most" }))
    local p = host.join(1, { can__0_5 = 1, can__0_2 = 2 })
    p.removeInventoryItem("can", 1)
    eq(host.bag(p), { can__0_2 = 2 })
end)

test("the_piece_that_was_used_last_is_the_one_a_script_takes", function()
    boot(can())
    local p, seen = host.join(1, { can__0_5 = 1, can__0_2 = 1 }), nil
    ESX.RegisterUsableItem("can", function(...) seen = { ... } end)
    ESX.UseItem(1, "can__0_5")
    eq(seen, { 1, "can", "can__0_5" })
    eq({ Core.SpendItem(1, "can") }, { true, 4, "can__0_4" })
    eq({ Core.SpendItem(1, "can") }, { true, 3, "can__0_3" })
    p.removeInventoryItem("can", 1)
    eq(host.bag(p), { can__0_2 = 1 })
    host.advance(200000)
    p.addInventoryItem("can", 1)
    host.advance(200000)
    p.removeInventoryItem("can", 1)
    eq(host.bag(p), { can__0_5 = 1 })
end)

test("old_events_come_for_the_piece_and_for_the_main_name_with_the_total", function()
    boot(can())
    local p = host.join(1, { can__0_2 = 1 })
    p.addInventoryItem("can", 1)
    eq(host.named("esx:onAddInventoryItem"), { { 1, "can__0_5", 1 }, { 1, "can", 2 } })
    host.events = {}
    p.removeInventoryItem("can", 1)
    eq(host.named("esx:onRemoveInventoryItem"), { { 1, "can__0_5", 0 }, { 1, "can", 1 } })
    host.events = {}
    Core.SpendItem(1, "can")
    eq(host.named("esx:onAddInventoryItem"), { { 1, "can__0_1", 1 } })
    eq(host.named("esx:onRemoveInventoryItem"), { { 1, "can__0_2", 0 } })
end)

test("a_script_that_takes_back_what_it_gave_gets_the_same_piece", function()
    boot(can())
    local p = host.join(1, { can__0_2 = 1 })
    p.addInventoryItem("can", 1)
    p.removeInventoryItem("can", 1)
    eq(host.bag(p), { can__0_2 = 1 })
end)

test("a_refund_gives_back_the_same_pieces_and_no_new_ones", function()
    boot(can())
    local p = host.join(1, { can__0_1 = 2, can__0_4 = 1 })
    host.invoking = "raven_crafting"
    p.removeInventoryItem("can", 3)
    eq(host.bag(p), {})
    host.invoking = "raven_admin"
    p.addInventoryItem("can", 1, nil, true)
    eq(host.bag(p), { can__0_5 = 1 })
    host.invoking = "raven_crafting"
    p.addInventoryItem("can", 2, "Refund", true)
    eq(host.bag(p), { can__0_5 = 1, can__0_4 = 1, can__0_1 = 1 })
    p.addInventoryItem("can", 1, "Refund", true)
    eq(host.bag(p), { can__0_5 = 1, can__0_4 = 1, can__0_1 = 2 })
    eq(p.weight, host.weighs(p))
end)

--@ One for each person

test("carry_counts_all_pieces_on_every_way_in", function()
    boot(vest())
    local p = host.join(1, { vest__0_3 = 1 })
    eq(p.canCarryItem("vest", 1), false)
    eq(p.canCarryItem("vest__1_16", 1), false)
    eq({ p.addInventoryItem("vest", 1) }, { false, "limit" })
    eq({ p.addInventoryItem("vest__1_16", 1) }, { false, "limit" })
    eq({ p.addInventoryItem("vest", 1, "staff", true) }, { false, "limit" })
    eq({ p.addInventoryItem("vest__0_3", 1, "staff", true) }, { false, "limit" })
    eq(p.addInventoryItems({ { "vest", 1 } }), 0)
    eq(p.setInventoryItem("vest", 2), false)
    eq(p.canSwapItem("bread", 0, "vest", 1), false)
    eq(p.canSwapItem("vest", 1, "vest", 1), true)
    eq(host.bag(p), { vest__0_3 = 1 })
    eq(ESX.Items.vest.limit, 1)
end)

test("scripts_that_look_at_count_and_limit_themselves_get_it_right", function()
    boot(can({ carry = 2 }))
    local p = host.join(1, { can__0_3 = 1 })
    local function room(name)
        local item = p.getInventoryItem(name)
        return item.limit < 0 or item.count + 1 <= item.limit
    end
    eq({ room("can"), room("can__0_3"), room("can__0_5") }, { true, true, true })
    p.addInventoryItem("can", 1)
    eq({ room("can"), room("can__0_3"), room("can__0_5"), room("can__0_1") }, { false, false, false, false })
    for _, owned in pairs(p.inventory) do
        eq(owned.count + 1 <= owned.limit, false)
    end
end)

test("who_has_more_keeps_them_and_gets_no_more", function()
    boot(vest())
    local p = host.join(1, { vest__0_8 = 3, vest__0_1 = 1 })
    eq(host.bag(p), { vest__0_8 = 3, vest__0_1 = 1 })
    eq({ p.addInventoryItem("vest", 1) }, { false, "limit" })
    eq({ Core.SpendItem(1, "vest") }, { true, 0, "vest__0_0" })
    eq({ p.removeInventoryItem("vest", 1) }, { true })
    eq(p.hasItem("vest", 3), true)
end)

test("a_refund_goes_back_in_past_carry_but_only_what_was_taken", function()
    boot(vest())
    local p = host.join(1, { vest__0_8 = 1, vest__0_2 = 1 })
    host.invoking = "raven_trunk"
    p.removeInventoryItem("vest__0_2", 1)
    eq({ p.addInventoryItem("vest__0_2", 2, "undo", true) }, { false, "limit" })
    eq({ p.addInventoryItem("vest__0_2", 1, "undo", true) }, { true })
    eq({ p.addInventoryItem("vest__0_2", 1, "undo", true) }, { false, "limit" })
    eq(host.bag(p), { vest__0_8 = 1, vest__0_2 = 1 })
end)

test("without_carry_the_limit_of_the_item_counts_and_staff_can_pass_it", function()
    boot(can(), { limits = { can = 2 } })
    local p = host.join(1, { can__0_1 = 2 })
    eq({ p.addInventoryItem("can", 1) }, { false, "limit" })
    eq({ p.addInventoryItem("can", 1, "staff", true) }, { true })
    eq(host.bag(p), { can__0_1 = 2, can__0_5 = 1 })
end)

--@ Spending

test("spending_changes_one_piece_and_keeps_the_weight", function()
    boot(can())
    local p = host.join(1, { can__0_3 = 2 })
    eq({ Core.SpendItem(1, "can") }, { true, 2, "can__0_2" })
    eq(host.bag(p), { can__0_3 = 1, can__0_2 = 1 })
    eq({ Core.SpendItem(1, "can__0_3", 3) }, { true, 0, "can__0_0" })
    eq(host.bag(p), { can__0_0 = 1, can__0_2 = 1 })
    eq(p.weight, 4)
    eq(p.weight, host.weighs(p))
end)

test("the_change_reaches_the_client_in_one_message", function()
    boot(can())
    host.join(1, { can__0_3 = 1 })
    Core.SpendItem(1, "can")
    eq(host.sent, { { "esx:inventorySync", 1, { 1, "can__0_3", 0, "can__0_2", 1 } } })
end)

test("spending_what_is_not_there_changes_nothing", function()
    boot(can())
    local p = host.join(1, { can__0_1 = 1, bread = 1 })
    eq({ Core.SpendItem(1, "can", 2) }, { false, "not_enough" })
    eq({ Core.SpendItem(1, "can__0_4") }, { false, "none" })
    eq({ Core.SpendItem(1, "bread") }, { false, "no_uses" })
    eq({ Core.SpendItem(1, "can", 0) }, { false, "invalid" })
    eq({ Core.SpendItem(1, "can", -1) }, { false, "invalid" })
    eq({ Core.SpendItem(9, "can") }, { false, "invalid" })
    eq({ Core.SpendItem(1, "can") }, { true, 0, "can__0_0" })
    eq({ Core.SpendItem(1, "can") }, { false, "empty" })
    eq(host.bag(p), { can__0_0 = 1, bread = 1 })
    p.dropping = true
    eq({ Core.SpendItem(1, "can") }, { false, "invalid" })
end)

test("empty_ones_are_skipped_while_another_one_has_something_left", function()
    boot(can())
    local p = host.join(1, { can__0_0 = 1, can__0_4 = 1 })
    eq({ Core.SpendItem(1, "can") }, { true, 3, "can__0_3" })
    eq(host.bag(p), { can__0_0 = 1, can__0_3 = 1 })
    eq({ host.exports.getItemLeft(1, "can") }, { 3, 5, "can__0_3" })
end)

test("the_last_use_can_leave_nothing", function()
    boot(can({ ending = "gone" }))
    local p = host.join(1, { can__0_1 = 1 })
    eq({ Core.SpendItem(1, "can") }, { true, 0 })
    eq(host.bag(p), {})
    eq(p.weight, 0)
    eq(host.named("esx:onRemoveInventoryItem"), { { 1, "can__0_1", 0 }, { 1, "can", 0 } })
end)

test("a_broken_one_says_so", function()
    boot(vest())
    host.join(1, { vest__0_1 = 1 })
    eq({ Core.SpendItem(1, "vest") }, { true, 0, "vest__0_0" })
    eq({ Core.SpendItem(1, "vest") }, { false, "broken" })
    eq(host.exports.getItemPieces(1, "vest"), { { base = "vest", name = "vest__0_0", left = 0, max = 8, tier = 0, state = "broken", count = 1 } })
end)

--@ Refill, repair and upgrade

test("a_refill_takes_the_price_and_fills_one", function()
    boot(can())
    local p = host.join(1, { can__0_1 = 2, bread = 1 })
    eq({ works(1, "can__0_1", "refill", { pay = true }) }, { true, 5, "can__0_5" })
    eq(host.bag(p), { can__0_1 = 1, can__0_5 = 1 })
    eq({ works(1, "can__0_1", "refill", { pay = true }) }, { false, "price" })
    eq({ works(1, "can__0_5", "refill", { pay = true }) }, { false, "full" })
    eq({ works(1, "can__0_1", "refill") }, { true, 5, "can__0_5" })
    eq(host.bag(p), { can__0_5 = 2 })
    eq(p.weight, host.weighs(p))
end)

test("a_refill_can_be_a_part_for_each_price", function()
    boot(can({ refill = { price = { account = "money", count = 10 }, amount = 2 } }))
    local p = host.join(1, { can__0_0 = 1 }, 25)
    eq({ works(1, "can", "refill", { pay = true }) }, { true, 2, "can__0_2" })
    eq({ works(1, "can", "refill", { pay = true }) }, { true, 4, "can__0_4" })
    eq({ works(1, "can", "refill", { pay = true }) }, { false, "price" })
    eq(p.getAccount("money").money, 5)
    eq({ works(1, "can", "refill", { amount = 9 }) }, { true, 5, "can__0_5" })
end)

test("two_requests_at_once_pay_once_and_change_once", function()
    boot(vest())
    local p = host.join(1, { vest__0_3 = 1, cloth = 2 }, 100)
    host.net["esx:itemWork"] = host.net["esx:itemWork"]
    source = 1
    host.net["esx:itemWork"]("vest__0_3", "repair")
    host.net["esx:itemWork"]("vest__0_3", "repair")
    eq(host.bag(p), { vest__0_8 = 1 })
    eq(p.getAccount("money").money, 0)
    local answers = {}
    for _, message in ipairs(host.sent) do
        if message[1] == "esx:itemWorked" then answers[#answers + 1] = { table.unpack(message, 3) } end
    end
    eq(answers, { { "repair", true, 8, "vest__0_8" }, { "repair", false, "none" } })
end)

test("a_request_from_a_client_that_makes_no_sense_changes_nothing", function()
    boot({ can = can().can, vest = vest({ repair = { menu = false } }).vest })
    local p = host.join(1, { can__0_1 = 1, vest__0_1 = 1, bread = 5, cloth = 9, iron = 9 }, 9999)
    local before = host.bag(p)
    source = 1
    for _, try in ipairs({
        { nil, "refill" }, { {}, "refill" }, { "can", "refill" }, { "bread", "refill" }, { "can__0_4", "refill" }, { "can__9_9", "refill" },
        { "can__0_1", "set" }, { "can__0_1", "spend" }, { "can__0_1", "repair" }, { "can__0_1", "upgrade" }, { "can__0_1", {} }, { "vest__0_1", "repair" },
        { ("x"):rep(500), "refill" },
    }) do
        host.net["esx:itemWork"](try[1], try[2])
    end
    host.locked = true
    host.net["esx:itemWork"]("can__0_1", "refill")
    host.locked, host.limited = false, true
    host.net["esx:itemWork"]("can__0_1", "refill")
    host.limited = false
    eq(host.bag(p), before)
    eq(p.getAccount("money").money, 9999)
end)

test("an_upgrade_keeps_what_is_spent_and_changes_the_label", function()
    boot(vest())
    local p = host.join(1, { vest__0_5 = 1, iron = 3 }, 500)
    eq({ works(1, "vest", "upgrade", { pay = true }) }, { true, 13, "vest__1_13" })
    eq(host.bag(p), { vest__1_13 = 1 })
    eq(p.inventory.vest__1_13.label, "Heavy vest")
    eq(p.getAccount("money").money, 0)
    eq({ works(1, "vest", "upgrade") }, { false, "highest" })
    eq({ works(1, "vest", "repair") }, { true, 16, "vest__1_16" })
end)

test("what_happens_to_the_uses_on_an_upgrade_can_be_chosen", function()
    for after, left in pairs({ spent = 13, same = 5, share = 10, full = 16 }) do
        boot(vest({ upgrades = { { uses = 16, after = after } } }))
        host.join(1, { vest__0_5 = 1 })
        eq({ works(1, "vest", "upgrade") }, { true, left, "vest__1_" .. left }, after)
    end
end)

test("a_broken_one_is_repaired_before_it_is_upgraded_or_filled", function()
    boot(vest({ refill = true }))
    host.join(1, { vest__0_0 = 1 })
    eq({ works(1, "vest", "upgrade") }, { false, "broken" })
    eq({ works(1, "vest", "refill") }, { false, "broken" })
    eq({ works(1, "vest", "repair") }, { true, 8, "vest__0_8" })
end)

test("nothing_is_paid_when_another_script_takes_the_piece_in_between", function()
    boot(vest())
    local p = host.join(1, { vest__0_3 = 1, cloth = 2 }, 100)
    host.onEvent = function(name, _, account)
        if name == "esx:removeAccountMoney" and account == "money" then
            host.onEvent = nil
            p.removeInventoryItem("vest__0_3", 1)
        end
    end
    eq({ works(1, "vest__0_3", "repair", { pay = true }) }, { false, "none" })
    eq(host.bag(p), { cloth = 2 })
    eq(p.getAccount("money").money, 100)
end)

test("a_script_can_refuse_and_hears_of_it_afterwards", function()
    boot(can())
    local p = host.join(1, { can__0_3 = 1 })
    host.cancel = true
    eq({ Core.SpendItem(1, "can") }, { false, "refused" })
    eq(host.bag(p), { can__0_3 = 1 })
    eq(host.named("esx:itemUsesChanged"), {})
    host.cancel = false
    Core.SpendItem(1, "can")
    local told = host.named("esx:itemUsesChanged")[1]
    eq({ told[1], told[2], told[3].left, told[4].left }, { 1, "spend", 3, 2 })
end)

test("an_item_that_costs_an_item_with_uses_takes_one_of_its_pieces", function()
    boot({ can = can().can, vest = vest({ repair = { price = { { item = "can", count = 1 } } } }).vest })
    local p = host.join(1, { vest__0_3 = 1, can__0_5 = 1, can__0_1 = 1 })
    eq({ works(1, "vest", "repair", { pay = true }) }, { true, 8, "vest__0_8" })
    eq(host.bag(p), { vest__0_8 = 1, can__0_5 = 1 })
    eq(p.weight, host.weighs(p))
end)

test("set_can_choose_any_piece_there_is", function()
    boot(vest())
    host.join(1, { vest__0_3 = 1 })
    eq({ Core.SetItemLeft(1, "vest", 12, { tier = 1 }) }, { true, 12, "vest__1_12" })
    eq({ Core.SetItemLeft(1, "vest", 99) }, { false, "invalid" })
    eq({ Core.SetItemLeft(1, "vest", 1, { tier = 5 }) }, { false, "invalid" })
end)

--@ What is stored under the main name, or under a name of before

test("the_main_name_in_a_saved_bag_is_a_full_piece", function()
    boot(can())
    local p = host.join(1, { can = 2, can__0_5 = 1, can__0_1 = 1, bread = 1 })
    eq(host.bag(p), { can__0_5 = 3, can__0_1 = 1, bread = 1 })
    eq(p.weight, 9)
end)

test("names_of_before_become_the_piece_with_that_many_uses", function()
    boot(can({ was = { old_can = 0, ["old_can_%d"] = "%d" } }))
    local p = host.join(1, { old_can = 1, old_can_2 = 1 })
    eq(host.bag(p), { can__0_0 = 1, can__0_2 = 1 })
    eq({ p.addInventoryItem("old_can_1", 1) }, { true })
    eq(p.getInventoryItem("old_can_1").count, 1)
    eq({ p.removeInventoryItem("old_can", 1) }, { true })
    eq(host.bag(p), { can__0_1 = 1, can__0_2 = 1 })
    eq(Core.ItemCatalog.old_can, nil)
end)

test("an_item_that_gets_uses_while_the_server_runs_changes_in_the_bags", function()
    boot({})
    local p = host.join(1, { can = 2 })
    Config.ItemUses = can()
    ESX.RefreshItems()
    eq(host.bag(p), { can__0_5 = 2 })
    eq(p.weight, 4)
    eq(p.getInventoryItem("can").count, 2)
end)

--@ The config changes later

test("fewer_uses_later_take_nothing_away", function()
    boot(can())
    local history = host.history
    boot(can({ uses = 3 }), { history = history })
    eq(#host.said, 1)
    local p = host.join(1, { can__0_5 = 1 })
    eq(host.bag(p), { can__0_5 = 1 })
    eq(p.inventory.can__0_5.count, 1)
    eq({ Core.SpendItem(1, "can") }, { true, 4, "can__0_4" })
    eq({ works(1, "can", "refill") }, { false, "full" })
    eq({ Core.SpendItem(1, "can", 2) }, { true, 2, "can__0_2" })
    eq({ works(1, "can", "refill") }, { true, 3, "can__0_3" })
    eq(p.addInventoryItem("can", 1), true)
    eq(host.bag(p), { can__0_3 = 2 })
end)

test("an_entry_that_is_gone_leaves_the_pieces_and_an_ordinary_item", function()
    boot(vest({ carry = false }))
    local history = host.history
    boot({}, { history = history })
    eq(#host.said, 2)
    local p = host.join(1, { vest__1_12 = 1, vest__0_2 = 1 })
    eq(host.bag(p), { vest__1_12 = 1, vest__0_2 = 1 })
    eq({ p.addInventoryItem("vest", 1) }, { true })
    eq(host.bag(p), { vest__1_12 = 1, vest__0_2 = 1, vest = 1 })
    eq(p.getInventoryItem("vest").count, 3)
    eq({ p.removeInventoryItem("vest", 3) }, { true })
    eq(host.bag(p), {})
    eq({ works(1, "vest__0_2", "repair") }, { false, "none" })
end)

test("the_item_itself_can_go_from_the_items_table", function()
    boot(vest())
    local history = host.history
    boot(vest(), { history = history, items = { bread = { "Bread", 1 } } })
    local p = host.join(1, { vest__0_4 = 1, vest = 1 })
    eq(host.bag(p), { vest__0_4 = 1 })
    eq(p.inventory.vest__0_4.label, "Vest")
    eq({ p.addInventoryItem("vest", 1) }, { false, "invalid" })
    eq({ p.removeInventoryItem("vest__0_4", 1) }, { true })
    eq({ p.addInventoryItem("vest__0_4", 1) }, { true })
end)

test("a_piece_nobody_knows_any_more_is_known_again", function()
    boot(can())
    local p = host.join(1, { can__0_9 = 1, can__3_2 = 1 })
    eq(host.bag(p), { can__0_9 = 1, can__3_2 = 1 })
    eq({ p.addInventoryItem("can__0_8", 1) }, { true })
    host.advance(1500)
    eq(Core.ItemCatalogUses.can.known, { ["0"] = 9, ["3"] = 2 })
    boot({}, {})
    local q = host.join(1, { can__0_2 = 1 })
    eq(host.bag(q), { can__0_2 = 1 })
end)

test("a_piece_of_an_item_that_is_gone_everywhere_is_kept_for_the_save", function()
    boot(can())
    local p = host.join(1, { nothing__0_2 = 1, bread = 1 })
    eq(host.bag(p), { bread = 1 })
    eq(p.unknownItems, { nothing__0_2 = 1 })
end)

test("a_name_a_client_made_up_does_not_become_an_item", function()
    boot(can())
    local p = host.join(1, {})
    eq(p.canCarryItem("can__0_500", 1), false)
    eq({ p.addInventoryItem("can__0_500", 1) }, { false, "invalid" })
    eq({ p.addInventoryItem("bread__0_500", 1) }, { false, "invalid" })
    eq(ESX.Items.can__0_500, nil)
    eq(#host.history, 1)
end)

--@ Lists, rules and mistakes

test("removing_a_list_checks_all_of_it_first", function()
    boot(can())
    local p = host.join(1, { can__0_1 = 1, can__0_4 = 1, bread = 1 })
    eq(p.removeInventoryItems({ can = 2, can__0_4 = 1 }), false)
    eq(p.removeInventoryItems({ can = 1, bread = 2 }), false)
    eq(host.bag(p), { can__0_1 = 1, can__0_4 = 1, bread = 1 })
    eq(p.removeInventoryItems({ { name = "can", count = 1 }, { name = "can__0_1", count = 1 } }), true)
    eq(host.bag(p), { bread = 1 })
end)

test("a_rule_for_the_item_holds_for_its_pieces", function()
    boot(can())
    ESX.SetItemRules("item", "can", { give = false })
    eq(ESX.ItemAllowed("item", "can__0_2", "give"), false)
    eq(ESX.ItemAllowed("item", "can__0_2", "drop"), true)
    eq(ESX.ItemAllowed("item", "bread", "give"), true)
end)

test("the_client_gets_the_rules_and_makes_the_same_list", function()
    boot({ can = can({ was = { old_can = 0 } }).can, vest = vest().vest })
    eq(Core.ItemCatalog.can, { "Watering can", 2, -1 })
    eq(Core.ItemCatalog.can__0_3, nil)
    local full = ItemUses.expand(Core.ItemCatalog, Core.ItemCatalogUses)
    for name, item in pairs(ESX.Items) do
        eq(full[name], { item.label, item.weight, item.limit, item.base }, name)
    end
    for name in pairs(full) do
        eq(ESX.Items[name] ~= nil, true, name)
    end
    eq(ESX.CatalogVersion(Core.ItemCatalog, Core.ItemCatalogUses), Core.ItemCatalogVersion)
    eq(ESX.CatalogVersion(Core.ItemCatalog) ~= Core.ItemCatalogVersion, true)
end)

test("mistakes_in_the_config_are_said_and_leave_an_ordinary_item", function()
    local function said(uses)
        boot(uses)
        return #host.said, ESX.Items.can__0_1 ~= nil
    end
    eq({ said({ can = { uses = 0 } }) }, { 1, false })
    eq({ said({ can = { uses = "many" } }) }, { 1, false })
    eq({ said({ can = { uses = 5000 } }) }, { 1, false })
    eq({ said({ can = { uses = 200 } }) }, { 1, true })
    eq({ said({ can = { uses = 5, carri = 1 } }) }, { 1, true })
    eq({ said({ can = { uses = 5, ending = "lost", first = "any", low = 3, carry = 0 } }) }, { 4, true })
    eq({ said({ nothing = { uses = 5 } }) }, { 1, false })
    eq({ said({ can = { uses = 5, refill = { price = { { item = "can", count = 1 } } } } }) }, { 1, true })
    eq({ said({ can = { uses = 5, refill = { price = { { item = "nope", count = 1 } } } } }) }, { 1, true })
    eq({ said({ can = { uses = 5, upgrades = { { uses = 9 }, { price = {} } } } }) }, { 1, true })
    eq({ said({ can = { uses = 5, refill = { prise = {} }, repair = { only = "worn" }, upgrades = { { uses = 9, aftr = "full" } } } }) }, { 3, true })
    eq({ said({ can = { uses = 5, refill = { only = "broken" }, repair = { only = "broken", menu = false, amount = 2 } } }) }, { 1, true })
    eq({ said("yes") }, { 1, false })
end)

test("using_the_main_name_takes_one_that_is_not_empty", function()
    boot(can())
    local got
    ESX.RegisterUsableItem("can", function(_, name, piece) got = { name, piece } end)
    host.join(1, { can__0_0 = 1, can__0_3 = 1, can__0_4 = 1 })
    ESX.UseItem(1, "can")
    eq(got, { "can", "can__0_3" })
end)

test("a_price_nobody_can_pay_is_not_offered_and_not_taken", function()
    boot({ can = { uses = 5, refill = { price = { { item = "nope", count = 1 } } } } })
    host.join(1, { can__0_1 = 1 })
    eq({ works(1, "can", "refill", { pay = true }) }, { false, "off" })
    eq(ItemUses.works(Core.ItemCatalogUses.can, 0, 1), nil)
end)

test("pictures_fall_back_to_the_step_before_and_then_to_the_main_one", function()
    boot(vest({ images = { full = "v_new", low = "v_low", broken = "v_broken" }, upgrades = { { uses = 16, images = { full = "v_heavy" } } } }))
    local family = Core.ItemCatalogUses.vest
    local function first(tier, left) return ItemUses.pictures(family, tier, left) end
    eq(first(0, 8), { "v_new", "vest" })
    eq(first(0, 5), { "v_new", "vest" })
    eq(first(0, 2), { "v_low", "vest" })
    eq(first(0, 0), { "v_broken", "vest" })
    eq(first(1, 16), { "v_heavy", "v_new", "vest" })
    eq(first(1, 1)[1], "v_heavy")
end)

test("every_name_a_screen_can_meet_is_described", function()
    boot(can({ images = { empty = "can_empty" } }))
    local pieces = ItemUses.pieces(Core.ItemCatalogUses)
    eq(pieces.can, { base = "can", tier = 0, left = 5, max = 5, state = "full", pictures = { "can" } })
    eq(pieces.can__0_0.pictures, { "can_empty", "can" })
    eq(pieces.can__0_1.state, "low")
    eq(pieces.bread, nil)
end)

test("the_player_library_counts_all_pieces_for_the_main_name", function()
    boot(can())
    host.join(1, { can__0_1 = 1, can__0_4 = 2, bread = 3 })
    local listen, asked = {}, 0
    local before, others, invoker = AddEventHandler, exports, GetInvokingResource
    IsDuplicityVersion = function() return true end
    AddEventHandler = function(name, fn) listen[name] = fn end
    GetInvokingResource = function() return "raven_core" end
    exports = { raven_core = setmetatable({}, { __index = function(_, name)
        return function(_, ...)
            asked = asked + 1
            if name == "getFields" then
                return { identifier = "a", items = { can__0_1 = 1, can__0_4 = 2, bread = 3 }, itemTotals = { can = 3 } }
            end
            return Core.CountItem(ESX.Players[1], select(2, ...))
        end
    end }) }
    local Player = load_module("raven_core/lib/player.lua") or RavenPlayer
    eq({ Player.getItemCount(1, "can"), Player.getItemCount(1, "can__0_4"), Player.hasItem(1, "can", 4), Player.getItemCounts(1).can, asked }, { 3, 2, false, nil, 1 })
    exports, AddEventHandler = others, before
    ESX.Players[1].removeInventoryItem("can__0_4", 1)
    GetInvokingResource = function() return "raven_core" end
    listen["esx:playerDataChanged"](1, "items", "can__0_4")
    listen["esx:playerDataChanged"](1, "items", "can", true)
    exports = { raven_core = { getItemCount = function(_, _, name) return Core.CountItem(ESX.Players[1], name) end } }
    eq({ Player.getItemCount(1, "can"), Player.getItemCount(1, "can__0_4") }, { 2, 1 })
    exports, GetInvokingResource = others, invoker
end)

test("without_an_entry_the_ordinary_item_is_taken_before_the_old_pieces", function()
    boot(can())
    boot({}, { history = host.history })
    local p = host.join(1, { can__0_2 = 2, can = 1 })
    eq({ p.getInventoryItem("can").count, p.removeInventoryItem("can", 2) }, { 3, true })
    eq(host.bag(p), { can__0_2 = 1 })
end)

test("the_shipped_examples_are_off_and_read_without_a_word", function()
    Config = {}
    load_module("raven_core/config/itemuses.lua")
    local examples, said = Config.ItemUses, {}
    eq(next(ItemUses.read(examples, error)), nil)
    for _, entry in pairs(examples) do entry.enabled = true end
    local read = ItemUses.read(examples, function(base, text, ...) said[#said + 1] = base .. text:format(...) end)
    eq({ said, read.tool_can.was.tool_wateringcan, read.tool_can.was.tool_wateringcan_3, #read.gear_vest.tiers }, { {}, "tool_can__0_0", "tool_can__0_3", 2 })
end)

--@ What a script took and gives back

test("what_was_taken_long_ago_is_not_given_back", function()
    boot(can())
    local p = host.join(1, { can__0_0 = 1 })
    host.invoking = "raven_admin"
    p.removeInventoryItem("can", 1)
    host.advance(3600000)
    eq(p.addInventoryItem("can", 1, "A present", true), true)
    eq(host.bag(p), { can__0_5 = 1 })
end)

test("carry_holds_for_a_present_long_after_something_was_taken", function()
    boot(vest())
    local p = host.join(1, { vest__0_2 = 1 })
    host.invoking = "raven_admin"
    p.removeInventoryItem("vest", 1)
    host.advance(3600000)
    host.invoking = "raven_economy"
    p.addInventoryItem("vest", 1)
    host.invoking = "raven_admin"
    eq({ p.addInventoryItem("vest", 1, "A present", true) }, { false, "limit" })
    eq(host.bag(p), { vest__0_8 = 1 })
    eq(#host.said, 1)
end)

test("a_piece_goes_back_only_once_also_without_force", function()
    for _, taken in ipairs({ "vest", "vest__0_2" }) do
        boot(vest())
        local p = host.join(1, { vest__0_2 = 1 })
        host.invoking = "raven_trunk"
        p.removeInventoryItem(taken, 1)
        eq(p.addInventoryItem("vest__0_2", 1), true)
        eq({ p.addInventoryItem(taken, 1, "Undone", true) }, { false, "limit" })
        eq(host.bag(p), { vest__0_2 = 1 })
    end
end)

test("many_different_pieces_all_come_back_as_they_were", function()
    boot(can({ uses = 30 }))
    local bag = {}
    for left = 0, 29 do bag["can__0_" .. left] = 1 end
    local p = host.join(1, bag)
    p.removeInventoryItem("can", 30)
    eq(p.addInventoryItem("can", 30, "Undone", true), true)
    eq(host.bag(p), bag)
end)

test("a_list_with_an_old_name_and_its_piece_counts_both", function()
    boot(can({ was = { old_can = 0 } }))
    local p = host.join(1, { can__0_0 = 1, can__0_5 = 1 })
    eq(p.removeInventoryItems({ old_can = 1, can__0_0 = 1 }), false)
    eq(host.bag(p), { can__0_0 = 1, can__0_5 = 1 })
    eq(p.removeInventoryItems({ old_can = 1, can__0_5 = 1 }), true)
    eq(host.bag(p), {})
end)

test("the_player_library_lists_an_item_that_lost_its_uses_after_a_change", function()
    boot(can())
    boot({}, { history = host.history })
    local p = host.join(1, { can__0_2 = 2, can = 2 })
    local listen, before, others, invoker = {}, AddEventHandler, exports, GetInvokingResource
    IsDuplicityVersion = function() return true end
    AddEventHandler = function(name, fn) listen[name] = fn end
    GetInvokingResource = function() return "raven_core" end
    exports = { raven_core = setmetatable({}, { __index = function(_, name)
        return function(_, ...) return host.exports[name](...) end
    end }) }
    local Player = load_module("raven_core/lib/player.lua") or RavenPlayer
    eq(Player.getItemCounts(1), { can__0_2 = 2, can = 2 })
    host.onEvent = function(name, ...) if name == "esx:playerDataChanged" then listen[name](...) end end
    p.removeInventoryItem("can", 1)
    eq({ Player.getItemCounts(1), Player.getItemCount(1, "can") }, { { can__0_2 = 2, can = 1 }, 3 })
    exports, AddEventHandler, GetInvokingResource = others, before, invoker
end)

test("with_net_item_events_an_item_that_lost_its_uses_is_told_with_its_own_count", function()
    boot(can())
    boot({}, { history = host.history })
    local p, told = host.join(1, { can__0_2 = 2, can = 2 }), {}
    Core.TellItemChange = function(...) told[#told + 1] = { ... } end
    p.removeInventoryItem("can", 1)
    p.removeInventoryItem("can__0_2", 1)
    eq(told, { { 1, "can", -1, 1 } })
end)
