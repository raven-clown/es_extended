load_module("raven_lib/shared/domain/row.lua")
load_module("raven_economy/shared/domain/view.lua")

local ACCOUNTS <const> = { money = { label = "Cash" } }

local SHOP <const> = {
    id = "fish",
    label = "Fish market",
    offers = {
        { id = "salmon", kind = "sell", trade = "sell", max = 10, give = { { t = "item", name = "salmon", count = 2 } }, get = { { t = "account", name = "money", count = 50 } } },
        { id = "rod", kind = "buy", trade = "buy", max = 1, reset = "day", give = { { t = "account", name = "money", count = 500 } }, get = { { t = "item", name = "rod", count = 1 } } },
    },
}

local function label(name)
    return name:upper()
end

local function text(reason)
    return "reason " .. reason
end

test("an_offer_travels_as_its_place_and_reads_back_from_the_config", function()
    local packed = EconomyView.pack(100, false, { { place = 2, left = 3, reset = 500, locked = 7 } }, { salmon = 4 }, { money = 20 })
    eq(packed.o, { { 2, 3, [4] = 500, [5] = 7 } })
    local view = EconomyView.read(SHOP, packed, label, ACCOUNTS, text)
    eq(view.now, 100)
    eq(view.accounts, { money = 20 })
    eq(#view.offers, 1)
    local offer = view.offers[1]
    eq({ offer.id, offer.label, offer.left, offer.reset, offer.period, offer.locked, offer.max }, { "rod", "ROD", 3, 500, "day", "reason 7", 1 })
    eq(offer.give, { { t = "account", name = "money", count = 500 } })
    eq(view.have, { rod = 0 })
    eq(view.labels, { rod = "ROD" })
end)

test("what_the_player_holds_is_filled_in_and_an_unknown_place_is_skipped", function()
    local view = EconomyView.read(SHOP, EconomyView.pack(1, true, { { place = 1 }, { place = 9 } }, { salmon = 4 }, {}), label, ACCOUNTS, text)
    eq({ #view.offers, view.offers[1].label, view.have.salmon, view.shop.rotates }, { 1, "SALMON", 4, true })
end)

test("an_offer_that_pays_an_account_shows_its_label", function()
    eq(EconomyView.label({ trade = "buy", get = { { t = "account", name = "money" } } }, label, ACCOUNTS), "Cash")
    eq(EconomyView.label({ label = "Bundle" }, label, ACCOUNTS), "Bundle")
end)

local SCRAP <const> = {
    id = "yard", label = "Yard", tickets = true,
    offers = { { id = "t", kind = "trade", trade = "trade", max = 5, give = { { t = "item", name = "scrap", count = 50 } }, get = { { t = "tickets", name = "tickets", count = 3 } } } },
}

test("the_tickets_of_the_gang_travel_with_its_name", function()
    local packed = EconomyView.pack(1, false, { { place = 1 } }, { scrap = 60 }, {}, { id = 7, name = "Hawks", tickets = 120, may = true })
    eq(packed.g, { 120, "Hawks" })
    local view = EconomyView.read(SCRAP, packed, label, ACCOUNTS, text, "Gang tickets")
    eq(view.gang, { tickets = 120, name = "Hawks" })
    eq(view.shop.tickets, true)
    eq(view.offers[1].label, "SCRAP")
    eq(view.offers[1].get, { { t = "tickets", name = "tickets", count = 3 } })
    eq(EconomyView.pack(1, false, {}, {}, {}, false).g, nil)
    eq(EconomyView.read(SCRAP, EconomyView.pack(1, false, {}, {}, {}), label, ACCOUNTS, text).gang, nil)
end)

test("a_shop_only_counts_as_one_with_tickets_while_such_an_offer_is_shown", function()
    local offers = { SCRAP.offers[1], SHOP.offers[1] }
    local yard = { id = "yard", label = "Yard", tickets = true, offers = offers }
    local function read(rows)
        return EconomyView.read(yard, EconomyView.pack(1, false, rows, {}, {}), label, ACCOUNTS, text).shop.tickets
    end
    eq({ read({ { place = 1 }, { place = 2 } }), read({ { place = 2 } }) }, { true, nil })
end)

test("a_ticket_offer_is_named_after_the_item_in_it", function()
    local tickets = { t = "tickets", name = "tickets", count = 3 }
    eq(EconomyView.label({ trade = "trade", give = { { t = "item", name = "scrap" } }, get = { tickets, { t = "item", name = "water" } } }, label, ACCOUNTS, "Gang tickets"), "WATER")
    eq(EconomyView.label({ trade = "trade", give = { { t = "account", name = "money" } }, get = { tickets } }, label, ACCOUNTS, "Gang tickets"), "Gang tickets")
end)
