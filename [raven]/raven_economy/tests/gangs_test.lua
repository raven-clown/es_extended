function vector3(x, y, z) return { x = x, y = y, z = z } end
load_module("raven_lib/shared/domain/notice.lua")
load_module("raven_lib/adapters/hooks.lua")
load_module("raven_lib/shared/domain/row.lua")

--@ A small stand-in for the scheduler: threads run until they wait, turn() lets every one of them go on
local clock, sleeping = 0, {}
function GetGameTimer() return clock end

local function resume(thread, ...)
    local ok, err = coroutine.resume(thread, ...)
    if not ok then
        error(err, 0)
    end
end
local function start(fn)
    resume(coroutine.create(fn))
end
function Wait()
    sleeping[#sleeping + 1] = coroutine.running()
    coroutine.yield()
end
local function turn(times)
    for _ = 1, times or 1 do
        clock = clock + 5
        local list = sleeping
        sleeping = {}
        for _, thread in ipairs(list) do
            resume(thread)
        end
    end
end
CreateThread = start
Citizen = {
    CreateThreadNow = start,
    Await = function(p)
        if not p.done then
            p.thread = coroutine.running()
            coroutine.yield()
        end
        return p.value
    end,
}
promise = {
    new = function()
        return {
            resolve = function(self, value)
                assert(not self.done, "resolved twice")
                self.done, self.value = true, value
                if self.thread then
                    resume(self.thread)
                end
            end,
        }
    end,
}

local handlers, answers, exported, lines = {}, {}, {}, {}
function AddEventHandler(name, fn)
    handlers[name] = handlers[name] or {}
    table.insert(handlers[name], fn)
end
local function tell(name, ...)
    for _, fn in ipairs(handlers[name] or {}) do
        fn(...)
    end
end
function AddStateBagChangeHandler() end
function RegisterCommand() end
function SetTimeout() end
function GetCurrentResourceName() return "raven_economy" end
function GetPlayerPed() return 1 end
function GetPlayerName() return "Somebody" end
function Player() return { state = {} } end
json = { encode = function(list)
    local out = {}
    for i, e in ipairs(list) do
        out[i] = ("%s %s %s"):format(e.t, e.name, e.count)
    end
    return table.concat(out, ", ")
end }

--@ raven_gangsystem as it answers in 1.6.0: one change after the other, saved with a wait, what is over the most is left out
local MOST <const> = 100
local gangs, members, state, saves, queue
local parts = { ready = true, asked = {} }
local function reset()
    gangs = {
        { id = 1, type = "gang", tier = 1, name = "Hawks", tickets = 10 },
        { id = 2, type = "family", tier = 1, name = "Vega", tickets = 50 },
    }
    members = { [1] = { [1] = true }, [2] = { [1] = true }, [3] = { [1] = false }, [5] = { [1] = false, [2] = true } }
    state, saves, queue = "started", true, { ticket = 0, serving = 1 }
end
reset()

local function change(sign)
    return function(_, id, amount)
        queue.ticket = queue.ticket + 1
        local mine = queue.ticket
        while queue.serving ~= mine do
            Wait(5)
        end
        local gang, has = gangs[id], gangs[id] and gangs[id].tickets
        local why = not gang and "no_gang" or not has and "cannot" or sign > 0 and has >= MOST and "tickets_full" or sign < 0 and has < amount and "few_tickets"
        if why then
            queue.serving = mine + 1
            return false, why
        end
        local by = sign > 0 and math.min(amount, MOST - has) or -amount
        Wait(0)
        if saves then
            gang.tickets = has + by
            tell("raven_gangsystem:tickets", { id = id }, has + by, by)
        end
        queue.serving = mine + 1
        if not saves then
            return false, "failed"
        end
        return has + by
    end
end

local system = {
    getGang = function(_, player, kind)
        for id, gang in ipairs(gangs) do
            if members[player] and members[player][id] ~= nil and (not kind or gang.type == kind) then
                return { id = id, type = gang.type, name = gang.name }
            end
        end
    end,
    getTypes = function() return { { name = "gang" }, { name = "family" } } end,
    getGangs = function() return gangs end,
    getTickets = function(_, id) return gangs[id] and gangs[id].tickets or nil end,
    hasRightIn = function(_, player, id, right) return right == "ticket_trade" and members[player] ~= nil and members[player][id] == true end,
    addTickets = change(1),
    removeTickets = change(-1),
    isReady = function() return parts.ready end,
}

--@ raven_gangsystem 1.7.0 hides the page of a part another resource does
local function newer()
    system.takeOver = function(_, part) table.insert(parts.asked, "take " .. part) return true end
    system.giveBack = function(_, part) table.insert(parts.asked, "give " .. part) return true end
end

function GetResourceState(name)
    return name == "raven_gangsystem" and state or "missing"
end

local bags, away, stock = {}, {}, nil
local function person(id)
    bags[id] = bags[id] or { scrap = 200, water = 0, money = 0 }
    local bag = bags[id]
    return {
        source = id, identifier = "char:" .. id,
        getName = function() return "Player " .. id end,
        getInventoryItem = function(name) return { count = bag[name] or 0 } end,
        getAccount = function(name) return bag[name] and { money = bag[name] } or nil end,
        getWeight = function() return 0 end,
        getMaxWeight = function() return 1000 end,
        addInventoryItem = function(name, n) bag[name] = bag[name] + n return true end,
        removeInventoryItem = function(name, n) bag[name] = bag[name] - n end,
        addAccountMoney = function(name, n) bag[name] = bag[name] + n end,
        removeAccountMoney = function(name, n) bag[name] = bag[name] - n end,
    }
end

local ESX = {
    GetItems = function() return stock or { scrap = { label = "Scrap", weight = 0 }, water = { label = "Water", weight = 0 } } end,
    RegisterServerCallback = function(name, fn) answers[name] = fn end,
    GetPlayerFromId = function(id) return not away[id] and person(id) or nil end,
    DiscordLog = function() end,
}
exports = setmetatable({
    raven_core = {
        getSharedObject = function() return ESX end,
        ledgerContext = function() end,
        meetsRequirement = function() return true end,
        getRank = function() return 0 end,
    },
    raven_gangsystem = system,
}, { __call = function(_, name, fn) exported[name] = fn end })
MySQL = {
    ready = function(cb) cb() end,
    query = { await = function() return {} end },
    prepare = { await = function() end },
}

local function load_all(shops, tickets)
    Config = {
        MaxTimes = 100, Reset = { at = "00:00", utcOffset = 0 }, RateLimit = { burst = 1000, refill = 1 }, Accounts = {}, Shops = shops, GangTickets = tickets,
    }
    handlers, answers = {}, {}
    for _, file in ipairs({
        "config/config.locale.lua", "config/config.events.lua", "shared/catalog.lua", "shared/domain/view.lua", "shared/domain/tickets.lua", "config/config.database.lua",
        "config/functions/config.framework.server.lua", "config/functions/config.functions.server.lua", "config/functions/config.gangs.server.lua",
        "server/period.lua", "server/usage.lua", "server/trade.lua", "server/main.lua",
    }) do
        load_module("raven_economy/" .. file)
    end
end

local SCRAP <const> = { id = "scrap", give = { { item = "scrap", count = 50 } }, get = { { tickets = 3 } } }
local WATER <const> = { id = "water", give = { { item = "scrap", count = 1 } }, get = { { item = "water" } } }
local STOCK <const> = { id = "stock", give = { { item = "scrap", count = 1 } }, get = { { tickets = 1 }, { item = "water" } }, stock = 1 }

local function shop(offers)
    return { { id = "s", points = { { coords = vector3(0, 0, 0), radius = 1000 } }, offers = offers or { SCRAP, WATER, STOCK } } }
end

local realLen = function() return 0 end
GetEntityCoords = function()
    return setmetatable({}, { __sub = function() return setmetatable({}, { __len = realLen }) end })
end

local function fresh(tickets)
    reset()
    bags, away, sleeping = {}, {}, {}
    load_all(shop(), tickets == nil and { enabled = true } or tickets)
    lines = {}
end

local function ask(name, id, ...)
    local got = {}
    local args = table.pack(...)
    start(function()
        answers[name](id, function(res) got.res = res end, "s", 1, table.unpack(args, 1, args.n))
    end)
    return got
end

local function trade(id, offer, times)
    return ask("raven_economy:trade", id, offer, times or 1)
end

local function reason(res)
    return res and RavenNotice.new(Config.Locale).key(res.reason)
end

local function places(id)
    local out = {}
    for _, row in ipairs(ask("raven_economy:open", id).res.view.o) do
        out[#out + 1] = { row[1], row[5] and RavenNotice.new(Config.Locale).key(row[5]) or nil }
    end
    return out
end

local printed = print
local function quiet(run)
    print = function(text) lines[#lines + 1] = text end
    local ok, err = pcall(run)
    print = printed
    if not ok then
        error(err, 0)
    end
end

test("a_member_with_the_right_gets_tickets_for_the_gang", function()
    fresh()
    local got = trade(1, "scrap", 2)
    eq(got.res, nil, "the answer waits until the tickets are saved")
    turn(3)
    eq(got.res.ok, true)
    eq({ gangs[1].tickets, bags[1].scrap }, { 16, 100 })
    eq(got.res.view.g, { 16, "Hawks" })
end)

test("the_window_shows_why_somebody_can_not_use_it", function()
    fresh()
    eq(places(1), { { 1 }, { 2 }, { 3 } })
    eq(places(3), { { 1, "gang_right" }, { 2 }, { 3, "gang_right" } })
    eq(places(4), { { 1, "no_gang" }, { 2 }, { 3, "no_gang" } })
    eq(ask("raven_economy:open", 4).res.view.g, nil)
end)

test("the_server_refuses_without_a_gang_or_the_right", function()
    fresh()
    eq(reason(trade(3, "scrap").res), "gang_right")
    eq(reason(trade(4, "scrap").res), "no_gang")
    turn(3)
    eq({ gangs[1].tickets, bags[3].scrap, bags[4].scrap }, { 10, 200, 200 })
end)

test("the_gang_where_the_member_has_the_right_gets_them", function()
    fresh()
    local got = trade(5, "scrap")
    turn(3)
    eq(got.res.ok, true)
    eq({ gangs[1].tickets, gangs[2].tickets }, { 10, 53 })
end)

test("without_the_gang_system_the_offers_are_gone_and_the_rest_works", function()
    for _, way in ipairs({ "missing", "stopped" }) do
        fresh()
        state = way
        eq(places(1), { { 2 } })
        eq(reason(trade(1, "scrap").res), "unavailable")
        eq(trade(1, "water").res.ok, true)
        eq({ bags[1].scrap, bags[1].water }, { 199, 1 })
    end
end)

test("with_tickets_off_there_the_offers_are_gone", function()
    fresh()
    gangs[1].tickets, gangs[2].tickets = nil, nil
    eq(places(1), { { 2 } })
    eq(places(4), { { 2 } })
    eq(reason(trade(1, "scrap").res), "unavailable")
    eq(reason(trade(4, "scrap").res), "unavailable")
end)

test("the_switch_leaves_the_offers_out", function()
    fresh({ enabled = false })
    eq(places(1), { { 1 } })
    eq(reason(trade(1, "scrap").res), "failed")
    eq(trade(1, "water").res.ok, true)
end)

test("a_wrong_switch_is_told_and_counts_as_off", function()
    quiet(function()
        reset()
        load_all(shop(), { enabled = "yes" })
    end)
    eq(#lines, 1)
    eq(lines[1]:find("Config.GangTickets", 1, true) ~= nil, true)
    eq(places(1), { { 1 } })
end)

test("more_than_the_gang_can_have_gives_everything_back", function()
    fresh()
    gangs[1].tickets = 98
    local got = trade(1, "scrap")
    turn(8)
    eq(reason(got.res), "tickets_full")
    eq({ gangs[1].tickets, bags[1].scrap }, { 98, 200 })
    gangs[1].tickets = 100
    got = trade(1, "stock")
    turn(8)
    eq(reason(got.res), "tickets_full")
    eq({ gangs[1].tickets, bags[1].scrap, bags[1].water }, { 100, 200, 0 })
    gangs[1].tickets = 99
    got = trade(1, "stock")
    turn(8)
    eq(got.res.ok, true, "a trade that failed does not use up the stock")
end)

test("a_save_that_fails_or_a_gang_that_is_gone_gives_the_items_back", function()
    fresh()
    saves = false
    local got = trade(1, "scrap")
    turn(3)
    eq(reason(got.res), "failed")
    eq({ gangs[1].tickets, bags[1].scrap }, { 10, 200 })
    fresh()
    queue.ticket = 1
    got = trade(1, "scrap")
    eq(bags[1].scrap, 150)
    gangs[1].tickets = nil
    queue.serving = 2
    turn(3)
    eq(reason(got.res), "failed")
    eq(bags[1].scrap, 200)
end)

test("members_who_trade_at_the_same_time_each_count_their_own", function()
    fresh()
    local a, b = trade(1, "scrap"), trade(2, "scrap", 2)
    turn(8)
    eq({ a.res.ok, b.res.ok, gangs[1].tickets }, { true, true, 19 })
    fresh()
    gangs[1].tickets = 96
    a, b = trade(1, "scrap"), trade(2, "scrap")
    turn(12)
    eq({ a.res.ok, reason(b.res), gangs[1].tickets }, { true, "tickets_full", 99 })
    eq({ bags[1].scrap, bags[2].scrap }, { 150, 200 })
end)

test("the_last_of_the_stock_is_held_while_the_tickets_are_saved", function()
    fresh()
    local a, b = trade(1, "stock"), trade(2, "stock")
    turn(6)
    eq({ a.res.ok, b.res.ok, reason(b.res) }, { true, false, "sold_out" })
    eq(gangs[1].tickets, 11)
end)

test("a_gang_system_that_stops_meanwhile_does_not_keep_the_items", function()
    fresh()
    local got = trade(1, "scrap")
    eq(bags[1].scrap, 150)
    sleeping = {}
    state = "stopping"
    quiet(function() tell("onResourceStop", "raven_gangsystem") end)
    eq(reason(got.res), "failed")
    eq(bags[1].scrap, 200)
    eq(#lines, 1, "the staff can look whether the tickets were saved")
end)

local function booted(ready, offers, tickets, missing)
    reset()
    bags, away, sleeping, stock = {}, {}, {}, nil
    parts = { ready = ready, asked = {} }
    state = missing and "missing" or "started"
    load_all(shop(offers), tickets or { enabled = true })
end

test("the_page_of_the_gang_window_is_taken_over_while_a_shop_gives_tickets", function()
    newer()
    booted(true)
    eq(parts.asked, { "take trade" })
    tell("raven_gangsystem:ready")
    eq(parts.asked, { "take trade", "take trade" }, "it forgot while it was restarted")
end)

test("a_gang_system_that_is_not_ready_is_asked_once_it_is", function()
    newer()
    for _, missing in ipairs({ false, true }) do
        booted(false, nil, nil, missing)
        eq(parts.asked, {})
        state, parts.ready = "started", true
        tell("raven_gangsystem:ready")
        eq(parts.asked, { "take trade" })
    end
end)

test("the_page_stays_when_no_shop_gives_tickets", function()
    newer()
    local GONE <const> = { id = "gone", give = { { item = "nothing", count = 1 } }, get = { { tickets = 1 } } }
    for _, case in ipairs({ { { WATER } }, { { SCRAP, WATER }, { enabled = false } }, { { GONE, WATER } } }) do
        quiet(function() booted(true, case[1], case[2]) end)
        tell("raven_gangsystem:ready")
        eq(parts.asked, {})
    end
end)

test("the_page_comes_back_when_the_items_of_the_offers_are_gone", function()
    newer()
    booted(true)
    stock = { water = { label = "Water", weight = 0 } }
    quiet(function() tell(Config.EventRoute.itemsRefreshed) end)
    eq(parts.asked, { "take trade", "give trade" })
    stock = nil
    tell(Config.EventRoute.itemsRefreshed)
    eq(parts.asked, { "take trade", "give trade", "take trade" })
end)

test("a_gang_system_without_the_export_goes_on_quietly", function()
    system.takeOver, system.giveBack, lines = nil, nil, {}
    quiet(function()
        booted(true)
        tell("raven_gangsystem:ready")
    end)
    eq(#lines, 0)
    eq(trade(1, "water").res.ok, true)
end)

test("a_relog_while_the_tickets_are_saved_does_not_bring_the_old_player_back", function()
    fresh()
    saves = false
    local old = person(1)
    trade(1, "scrap")
    tell("esx:playerDropped", 1)
    bags[1] = { scrap = 5, water = 0, money = 0 }
    ask("raven_economy:open", 1)
    quiet(function() turn(3) end)
    eq({ old.getInventoryItem("scrap").count, bags[1].scrap }, { 150, 5 })
    eq(lines[1]:find("item scrap 50", 1, true) ~= nil, true)
end)

test("no_hook_runs_for_another_character_on_the_same_id", function()
    fresh()
    local ran = 0
    Config.Hooks.OnTrade = function() ran = ran + 1 end
    trade(1, "scrap")
    tell("esx:playerDropped", 1)
    turn(3)
    eq({ gangs[1].tickets, ran }, { 13, 0 })
    trade(1, "scrap")
    turn(3)
    eq(ran, 1)
end)

test("a_trade_that_waits_is_told_when_one_of_both_stops", function()
    for _, name in ipairs({ "raven_gangsystem", "raven_economy" }) do
        fresh()
        local logged = {}
        Config.FrameworkLog = function(_, title, _, text) logged[#logged + 1] = title .. " " .. text end
        trade(1, "scrap")
        quiet(function() tell("onResourceStop", name) end)
        eq({ #lines, #logged }, { 1, 1 }, name)
        for _, text in ipairs({ lines[1], logged[1] }) do
            eq({ text:find("Player 1", 1, true) ~= nil, text:find("3", 1, true) ~= nil }, { true, true }, text)
        end
    end
end)

test("somebody_without_a_gang_sees_the_offers_as_soon_as_the_gangs_were_read", function()
    booted(false)
    local all = gangs
    gangs = {}
    eq(#places(4), 1)
    gangs, parts.ready = all, true
    eq(#places(4), 3)
    tell("raven_gangsystem:ready")
    eq(#places(4), 3)
end)

test("the_tickets_of_the_gang_are_only_sent_with_an_offer_for_them", function()
    booted(true, { { id = "x", give = SCRAP.give, get = SCRAP.get, hideLocked = true }, WATER })
    eq(ask("raven_economy:open", 1).res.view.g ~= nil, true)
    eq(ask("raven_economy:open", 3).res.view.g, nil)
end)

test("what_can_not_go_back_to_somebody_who_left_is_told", function()
    fresh()
    saves = false
    trade(1, "scrap")
    away[1] = true
    tell("esx:playerDropped", 1)
    quiet(function() turn(3) end)
    eq(bags[1].scrap, 150)
    eq(#lines, 1)
    eq(lines[1]:find("item scrap 50", 1, true) ~= nil, true)
end)
