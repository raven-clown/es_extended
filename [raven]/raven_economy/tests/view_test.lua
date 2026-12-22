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
