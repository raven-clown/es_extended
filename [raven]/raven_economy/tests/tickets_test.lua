local Tickets = load_module("raven_economy/shared/domain/tickets.lua")

local PLAIN <const> = { id = "a" }
local OFFER <const> = { id = "b", tickets = 3 }

test("only_a_real_true_turns_the_ticket_offers_on", function()
    eq({ Tickets.on({ enabled = true }) }, { true })
    eq({ Tickets.on({ enabled = false }) }, { false })
    for _, wrong in ipairs({ "yes", 1, "true" }) do
        local on, why = Tickets.on({ enabled = wrong })
        eq({ on, type(why) }, { false, "string" })
    end
    eq((Tickets.on(true)), false)
    eq((Tickets.on(nil)), false)
    eq(type(select(2, Tickets.on(nil))), "string")
end)

test("other_offers_never_ask_for_a_gang", function()
    eq(Tickets.why(PLAIN, nil), nil)
    eq(Tickets.why(PLAIN, false), nil)
end)

test("a_ticket_offer_needs_a_gang_and_the_right_in_it", function()
    eq(Tickets.why(OFFER, nil), "unavailable")
    eq(Tickets.why(OFFER, false), "no_gang")
    eq(Tickets.why(OFFER, { id = 1, may = false }), "gang_right")
    eq(Tickets.why(OFFER, { id = 1 }), "gang_right")
    eq(Tickets.why(OFFER, { id = 1, may = true }), nil)
end)

test("ticket_offers_are_only_there_when_tickets_are", function()
    eq(Tickets.shown(PLAIN, nil), true)
    eq(Tickets.shown(OFFER, nil), false)
    eq(Tickets.shown(OFFER, false), true)
    eq(Tickets.shown(OFFER, { id = 1 }), true)
end)

test("a_list_is_looked_through_for_ticket_offers", function()
    eq(Tickets.any({ PLAIN }), false)
    eq(Tickets.any({ PLAIN, OFFER }), true)
end)
