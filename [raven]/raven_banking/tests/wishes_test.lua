load_module("raven_banking/tests/world.lua")

--@ Asking before a large transfer, people who are pinned, what somebody saves for, who may write to whom, and receipts as items

local DOES, READS, KIND
local request = 0
local SARA <const>, OMAR <const>, MAY <const> = 1, 2, 3
local NAMES <const> = { "sara", "omar", "may" }
local ATM <const>, BRANCH <const> = 1, 2
local ALL <const> = 3 * 510000

local function answerOf(number)
    for i = #W.sent, 1, -1 do
        local row = W.sent[i]
        if row.name == "raven_banking:answer" and row.args[1] == number then
            return table.unpack(row.args, 2, row.args.n)
        end
    end
end

--@ A no of the window counts as something the player was told
local function heard(playerId, ok, key, kind, ...)
    if ok == false then
        W.said[#W.said + 1] = { to = playerId, key = key, kind = kind, args = { ... } }
    end
    return ok, key, kind, ...
end

local function send(event, playerId, what, ...)
    request = request + 1
    W.events[event](playerId, request, what, ...)
    W.run(3000)
    return heard(playerId, answerOf(request))
end

local function move(playerId, action, ...)
    return send("raven_banking:move", playerId, assert(DOES[action], action), ...)
end

--@ Answered after this many milliseconds and not later, for a button that is held
local function after(ms, playerId, action, ...)
    request = request + 1
    W.events["raven_banking:move"](playerId, request, DOES[action], ...)
    W.run(ms)
    return heard(playerId, answerOf(request))
end

local function out(name, ...)
    return W.call(W.out[name], ...)
end

local function open(playerId, place)
    W.events["raven_banking:use"](playerId, place or BRANCH, 1)
    W.run(300)
end

local function last(playerId, name)
    for i = #W.sent, 1, -1 do
        if W.sent[i].to == playerId and W.sent[i].name == name then
            return W.sent[i].args
        end
    end
end

local function said(playerId, key)
    for i = #W.said, 1, -1 do
        if W.said[i].to == playerId and W.said[i].key == key then
            return W.said[i]
        end
    end
end

local function shown(playerId, number)
    open(playerId)
    for _, account in ipairs(BankWire.accounts.unpackAll(last(playerId, "raven_banking:show")[4])) do
        if account.number == number then
            return account
        end
    end
end

local function mainOf(name)
    return out("getAccount", "main:" .. name).number
end

local function boot(change)
    W.boot(change)
    DOES, READS, KIND = BankWire.DOES, BankWire.READS, BankMove.KIND
    for id, name in ipairs(NAMES) do
        W.enter(id, name)
    end
    W.run(1000)
end

local function start(features, change)
    W.fresh()
    for _, name in ipairs(NAMES) do
        W.character(name, 10000, 500000)
    end
    local function all(config)
        config.Accounts.personal.create = { most = 2 }
        for name, value in pairs(features or {}) do
            config.Features[name] = value
        end
        if change then
            change(config)
        end
    end
    boot(all)
    for id in ipairs(NAMES) do
        open(id)
    end
    W.said, W.flags = {}, {}
    return all
end

local function clean(total)
    W.run(5000)
    eq(W.total() + W.fees(), total or ALL)
    eq(W.wrong(), {})
    eq(W.errors, {})
    eq(W.unfinished(), 0)
end

local function bank(playerId)
    return W.players[playerId].bank
end

local function savings(playerId)
    assert(move(playerId, "open", BankAccounts.book.kind("personal").index, 1, "Trip"))
    for _, account in ipairs(W.accounts) do
        if account.kind == "personal" and account.owner == NAMES[playerId] then
            return account.number
        end
    end
end

local function count(rows)
    local many, one = 0, nil
    for id in pairs(rows) do
        many, one = many + 1, id
    end
    return many, one
end

local HOLD <const> = { confirm = { from = 1000, with = "hold", seconds = 1.2, own = false } }

--@ Asking first

test("confirm: a large transfer waits for the button, a small one does not", function()
    start(HOLD)
    local mine, theirs = mainOf("sara"), mainOf("omar")
    assert(move(SARA, "transfer", mine, 999, theirs))
    eq(bank(OMAR), 500999)
    eq((after(100, SARA, "transfer", mine, 1000, theirs)), false)
    assert(said(SARA, "confirm"))
    eq((after(500, SARA, "transfer", mine, 1000, theirs, nil, true)), false, "the button was not held long enough")
    eq(bank(OMAR), 500999)
    W.run(600)
    assert(move(SARA, "transfer", mine, 1000, theirs, nil, true))
    eq(bank(OMAR), 501999)
    eq((move(SARA, "transfer", mine, 1000, theirs, nil, true)), false, "one time holds for one transfer")
    eq(bank(OMAR), 501999)
    eq(W.flags, {})
    clean()
end)

test("confirm: a button that just went down never sends anything", function()
    start(HOLD)
    local mine, theirs = mainOf("sara"), mainOf("omar")
    local has = bank(OMAR)
    for _, amount in ipairs({ 5, 1000 }) do
        eq((move(SARA, "transfer", mine, amount, theirs, nil, false)), false)
        assert(said(SARA, "confirm"))
        eq(bank(OMAR), has)
        W.run(1200)
        assert(move(SARA, "transfer", mine, amount, theirs, nil, true))
        has = has + amount
        eq(bank(OMAR), has)
    end
    clean()
end)

test("confirm: it only counts for what was asked", function()
    start(HOLD)
    local mine, theirs, third = mainOf("sara"), mainOf("omar"), mainOf("may")
    move(SARA, "transfer", mine, 1000, theirs)
    eq((move(SARA, "transfer", mine, 90000, theirs, nil, true)), false, "another amount")
    eq((move(SARA, "transfer", mine, 1000, third, nil, true)), false, "somebody else")
    move(SARA, "transfer", mine, 1000, theirs)
    W.run(121000)
    open(SARA)
    eq((move(SARA, "transfer", mine, 1000, theirs, nil, true)), false, "too long ago")
    for _, wrong in ipairs({ "1234", 1, false, {} }) do
        eq((move(SARA, "transfer", mine, 1000, theirs, nil, wrong)), false)
    end
    eq({ bank(OMAR), bank(MAY) }, { 500000, 500000 })
    clean()
end)

test("confirm: own accounts are not asked about, except when the config says so", function()
    for _, own in ipairs({ false, true }) do
        start({ confirm = { from = 1000, own = own } })
        local mine, saved = mainOf("sara"), savings(SARA)
        eq((move(SARA, "transfer", mine, 5000, saved)) == true, not own)
    end
end)

test("confirm: with the PIN, and with the button for an account without one", function()
    start({ confirm = { from = 1000, with = "pin" }, pin = { digits = 4, tries = 3, minutes = 15 } })
    local mine, theirs = mainOf("sara"), mainOf("omar")
    eq((move(SARA, "transfer", mine, 1000, theirs)), false)
    assert(said(SARA, "confirm"), "no PIN yet")
    assert(move(SARA, "transfer", mine, 1000, theirs, nil, true))
    assert(move(SARA, "code", mine, "4711"))
    W.said = {}
    eq((move(SARA, "transfer", mine, 2000, theirs)), false)
    assert(said(SARA, "confirm_pin"))
    eq((move(SARA, "transfer", mine, 2000, theirs, nil, true)), false, "the button does not stand for a PIN")
    eq((move(SARA, "transfer", mine, 2000, theirs, nil, "1111")), false)
    eq(said(SARA, "pin_wrong").args[1], 2)
    assert(move(SARA, "transfer", mine, 2000, theirs, nil, "4711"))
    eq(bank(OMAR), 503000)
    for _ = 1, 3 do
        move(SARA, "transfer", mine, 2000, theirs, nil, "1111")
    end
    assert(said(SARA, "pin_locked"))
    eq((move(SARA, "transfer", mine, 2000, theirs, nil, "4711")), false, "it is closed for a while")
    eq(bank(OMAR), 503000)
    clean()
end)

local function phone(features)
    return function(config)
        config.Channels.phone.features = features
    end
end

test("confirm: a phone is only asked when it says it can", function()
    start(HOLD)
    eq(out("getInfo", "phone").features.confirm, false)
    assert(out("pay", SARA, mainOf("sara"), mainOf("omar"), 5000))
    eq(bank(OMAR), 505000)
end)

test("confirm: a phone gets what to ask for and pays with the answer", function()
    start(HOLD, phone({}))
    local mine, theirs = mainOf("sara"), mainOf("omar")
    eq(out("getInfo", "phone").features.confirm, { from = 1000, with = "hold", seconds = 1.2, own = false })
    eq({ out("pay", SARA, mine, theirs, 5000, { ref = "a" }) }, { false, "confirm", { with = "hold", seconds = 1.2 } })
    W.run(1300)
    local ok, id = out("pay", SARA, mine, theirs, 5000, { ref = "a", confirm = true })
    assert(ok, id)
    eq((select(2, out("pay", SARA, mine, theirs, 5000, { ref = "a" }))), id, "the same payment again is answered without asking")
    eq(bank(OMAR), 505000)
    eq({ out("makeEnvelope", SARA, mine, 3000, { shares = 1 }) }, { false, "confirm", { with = "hold", seconds = 1.2 } })
    W.run(1300)
    eq((out("pay", SARA, mine, theirs, 3000, { confirm = true })), false, "an envelope is not a payment")
    eq((out("makeEnvelope", SARA, mine, 3000, { shares = 1, confirm = true })), false)
    W.run(1300)
    assert(out("makeEnvelope", SARA, mine, 3000, { shares = 1, confirm = true }))
    eq(bank(SARA), 492000)
    eq(W.flags, {})
end)

test("confirm: a phone with a PIN", function()
    start({ confirm = { from = 1000, with = "pin" }, pin = { digits = 4 } }, phone({}))
    local mine, theirs = mainOf("sara"), mainOf("omar")
    assert(move(SARA, "code", mine, "4711"))
    eq({ out("pay", SARA, mine, theirs, 5000) }, { false, "confirm", { with = "pin", digits = 4 } })
    eq({ out("pay", SARA, mine, theirs, 5000, { confirm = "1234" }) }, { false, "pin_wrong", 2 })
    eq({ out("pay", SARA, mine, theirs, 5000, { confirm = "12" }) }, { false, "refused" })
    assert(out("pay", SARA, mine, theirs, 5000, { confirm = "4711" }))
    eq({ bank(OMAR), #W.flags }, { 505000, 0 })
end)

test("confirm: a transfer that repeats is asked about once, when it is made", function()
    start({ confirm = HOLD.confirm, schedule = true })
    local mine, theirs = mainOf("sara"), mainOf("omar")
    eq((move(SARA, "schedule", mine, 2000, theirs, "Rent", 1, 3)), false)
    assert(said(SARA, "confirm"))
    eq({ (count(W.schedules)), bank(OMAR) }, { 0, 500000 })
    assert(move(SARA, "schedule", mine, 2000, theirs, "Rent", 1, 3, true))
    eq({ (count(W.schedules)), bank(OMAR) }, { 1, 502000 })
    W.run(86400000 + 120000)
    eq(bank(OMAR), 504000)
    clean()
end)

test("confirm: a second person is asked after the first one is sure, and confirms nothing twice", function()
    start({ confirm = HOLD.confirm, approve = { from = 5000 } })
    W.hire(SARA, "police", 4, true)
    W.hire(OMAR, "police", 4, true)
    W.run(300)
    W.saveAll()
    local number = out("getAccount", "job:police").number
    assert(out("add", number, 100000))
    open(SARA)
    open(OMAR)
    eq((move(SARA, "transfer", number, 6000, mainOf("may"))), false)
    assert(said(SARA, "confirm"))
    eq((count(W.approvals)), 0)
    eq((move(SARA, "transfer", number, 6000, mainOf("may"), nil, true)), false)
    assert(said(SARA, "approval_asked"))
    local many, id = count(W.approvals)
    eq(many, 1)
    assert(move(OMAR, "judge", id, true))
    eq(bank(MAY), 506000)
    clean(ALL + 100000)
end)

test("confirm: what a second person was asked about only stands for exactly that", function()
    start({ confirm = HOLD.confirm, approve = { from = 5000 } }, phone({}))
    W.hire(SARA, "police", 4, true)
    W.hire(OMAR, "police", 4, true)
    W.run(300)
    W.saveAll()
    local number = out("getAccount", "job:police").number
    assert(out("add", number, 100000))
    eq((select(2, out("pay", SARA, number, mainOf("may"), 6000, { ref = "a" }))), "confirm")
    W.run(1300)
    eq((select(2, out("pay", SARA, number, mainOf("may"), 6000, { ref = "a", confirm = true }))), "approval_asked")
    eq((select(2, out("pay", SARA, number, mainOf("may"), 6000, { ref = "a" }))), "approval_asked", "the same one again only says how it stands")
    eq({ (out("pay", SARA, number, mainOf("may"), 4000, { ref = "a" })) }, { false }, "another amount")
    eq({ (out("pay", SARA, number, mainOf("omar"), 6000, { ref = "a" })) }, { false }, "somebody else")
    eq({ (out("pay", SARA, mainOf("sara"), mainOf("may"), 4000, { ref = "a" })) }, { false }, "another account")
    eq({ bank(MAY), bank(OMAR) }, { 500000, 500000 })
    clean(ALL + 100000)
end)

test("a reference that waits for a second person is not free for anything else, and the yes still sends the money", function()
    start({ confirm = false, approve = { from = 5000 } })
    W.hire(SARA, "police", 4, true)
    W.hire(OMAR, "police", 4, true)
    W.run(300)
    W.saveAll()
    local number = out("getAccount", "job:police").number
    assert(out("add", number, 100000))
    eq({ out("pay", SARA, number, mainOf("may"), 6000, { ref = "a" }) }, { false, "approval_asked" })
    eq({ out("pay", SARA, mainOf("sara"), mainOf("omar"), 100, { ref = "a" }) }, { false, "ref_used" })
    eq({ out("pay", OMAR, mainOf("omar"), mainOf("may"), 100, { ref = "a" }) }, { false, "ref_used" })
    open(OMAR)
    local _, id = count(W.approvals)
    assert(move(OMAR, "judge", id, true))
    eq({ bank(MAY), bank(OMAR), bank(SARA) }, { 506000, 500000, 500000 })
    clean(ALL + 100000)
end)

test("a yes is only taken for paid when that very payment was made", function()
    start({ confirm = false, approve = { from = 5000 } })
    W.hire(SARA, "police", 4, true)
    W.hire(OMAR, "police", 4, true)
    W.run(300)
    W.saveAll()
    local number = out("getAccount", "job:police").number
    assert(out("add", number, 100000))
    eq({ out("pay", SARA, number, mainOf("may"), 6000, { ref = "a" }) }, { false, "approval_asked" })
    assert(out("add", mainOf("sara"), 50, { ref = "a" }))
    open(OMAR)
    local _, id = count(W.approvals)
    eq((move(OMAR, "judge", id, true)), false)
    assert(said(OMAR, "ref_used"))
    eq(bank(MAY), 500000)
    eq(W.approvals[id].state, BankOffice.WAITING)
end)

test("confirm: money of a job or of somebody else is asked about, also on the way to the own account", function()
    start({ confirm = HOLD.confirm })
    W.hire(SARA, "police", 4, true)
    W.run(300)
    W.saveAll()
    local number = out("getAccount", "job:police").number
    assert(out("add", number, 100000))
    open(SARA)
    eq((move(SARA, "transfer", number, 90000, mainOf("sara"))), false)
    assert(said(SARA, "confirm"))
    eq(bank(SARA), 500000)
    assert(move(SARA, "transfer", number, 90000, mainOf("sara"), nil, true))
    clean(ALL + 100000)
end)

test("confirm: false never sends anything, also where nobody is asked", function()
    start(HOLD)
    local mine, theirs = mainOf("sara"), mainOf("omar")
    local ok, why, how = out("pay", SARA, mine, theirs, 5000, { confirm = false })
    eq({ ok, why, how.with, how.seconds }, { false, "confirm", "hold", 0 })
    eq((out("makeEnvelope", SARA, mine, 3000, { shares = 1, confirm = false })), false)
    eq(bank(OMAR), 500000)
    assert(out("pay", SARA, mine, theirs, 5000, { confirm = true }))
    clean()
end)

test("confirm: closing the window forgets a button that is held", function()
    start(HOLD)
    local mine, theirs = mainOf("sara"), mainOf("omar")
    eq((move(SARA, "transfer", mine, 5000, theirs, nil, false)), false)
    W.events["raven_banking:leave"](SARA)
    open(SARA)
    eq((move(SARA, "transfer", mine, 5000, theirs, nil, true)), false)
    eq(bank(OMAR), 500000)
end)

--@ Pinned people

local function pinned(playerId)
    local _, _, _, list = send("raven_banking:read", playerId, READS.people)
    return BankWire.people.unpackAll(list)
end

test("favorites: pin, name, take away, and only for whoever pinned them", function()
    start()
    local omar, may = mainOf("omar"), mainOf("may")
    assert(move(SARA, "favorite", omar, "  Brother "))
    assert(move(SARA, "favorite", may, ""))
    eq({ #pinned(SARA), pinned(SARA)[1].number, pinned(SARA)[1].name, pinned(SARA)[2].name }, { 2, omar, "Brother" })
    eq(#pinned(OMAR), 0)
    assert(move(SARA, "favorite", omar, "Big brother"))
    eq({ #pinned(SARA), pinned(SARA)[1].name }, { 2, "Big brother" })
    assert(move(SARA, "favorite", omar, false))
    eq({ #pinned(SARA), pinned(SARA)[1].number }, { 1, may })
    assert(move(SARA, "favorite", omar, false), "gone already is fine")
    eq(W.errors, {})
end)

test("favorites: not too many, not the own account, not a number nobody has", function()
    start({ favorites = { most = 1 } })
    eq((move(SARA, "favorite", mainOf("sara"), "")), false)
    assert(said(SARA, "favorite_own"))
    eq((move(SARA, "favorite", 1234567890, "")), false)
    assert(said(SARA, "bad_number"))
    assert(move(SARA, "favorite", mainOf("omar"), ""))
    eq((move(SARA, "favorite", mainOf("may"), "")), false)
    eq(said(SARA, "favorite_most").args[1], 1)
    assert(move(SARA, "favorite", mainOf("omar"), "x"), "the one there is can still get a name")
    eq(#W.flags, 0)
    eq((move(SARA, "favorite", mainOf("omar"), 5)), false)
    eq((move(SARA, "favorite", "x", "")), false)
    eq({ #W.flags, #W.favorites }, { 2, 1 })
end)

test("favorites: wrong numbers count here like at a transfer", function()
    start()
    for i = 1, 40 do
        move(SARA, "favorite", 1100000000 + i, "")
    end
    assert(said(SARA, "wrong_numbers"))
end)

test("favorites: for a phone, and off", function()
    start()
    local omar = mainOf("omar")
    assert(out("setFavorite", SARA, omar, "Boss", "phone"))
    local list = out("getFavorites", SARA, "phone")
    eq({ #list, list[1].number, list[1].name }, { 1, omar, "Boss" })
    eq({ out("setFavorite", SARA, omar, 5, "phone") }, { false, "refused" })
    assert(out("setFavorite", SARA, omar, false, "phone"))
    eq(out("getFavorites", SARA, "phone"), {})
    eq(W.flags, {})
    start({ favorites = false })
    eq({ out("setFavorite", SARA, mainOf("omar"), "x", "phone") }, { false, "not_here" })
    eq((move(SARA, "favorite", mainOf("omar"), "")), false)
    eq({ #pinned(SARA), #W.favorites }, { 0, 0 })
end)

--@ Goals

test("goal: set, seen, and taken away", function()
    start()
    local number = savings(SARA)
    assert(move(SARA, "settings", number, 2, "Trip", 0, 25000))
    eq({ shown(SARA, number).goal, shown(SARA, mainOf("sara")).goal }, { 25000 })
    boot()
    eq(shown(SARA, number).goal, 25000)
    assert(move(SARA, "settings", number, 2, "Trip", 0))
    eq(shown(SARA, number).goal, 25000, "a window that says nothing changes nothing")
    assert(move(SARA, "settings", number, 2, "Trip", 0, 0))
    eq(shown(SARA, number).goal, 0)
    eq(W.flags, {})
end)

test("goal: only for kinds that have one, and only amounts", function()
    start()
    local number = savings(SARA)
    eq((move(SARA, "settings", mainOf("sara"), 1, "", 0, 500)), false)
    assert(said(SARA, "not_here"))
    eq((move(SARA, "settings", number, 3, "Other", 0, 10 ^ 15 // 1 | 0)), false)
    eq((move(SARA, "settings", number, 3, "Other", 0, -5)), false)
    eq((move(SARA, "settings", number, 3, "Other", 0, "x")), false)
    eq((move(OMAR, "settings", number, 3, "Other", 0, 500)), false)
    eq({ shown(SARA, number).goal, shown(SARA, number).name }, { 0, "Trip" }, "nothing of it was saved")
    start({ goal = { kinds = { "main" } } })
    assert(move(SARA, "settings", mainOf("sara"), 1, "", 0, 500))
    eq({ shown(SARA, mainOf("sara")).goal, shown(SARA, savings(SARA)).goal }, { 500 })
end)

test("goal: for a phone, and off", function()
    start()
    local number = savings(SARA)
    eq({ out("setGoal", SARA, number, 9000, "phone") }, { true, number })
    local goals = {}
    for _, row in ipairs(out("getAccounts", SARA, { channel = "phone" })) do
        goals[row.number] = row.goal
    end
    eq(goals, { [number] = 9000 })
    eq({ out("setGoal", SARA, number, "a lot", "phone") }, { false, "bad_amount" })
    eq({ out("setGoal", SARA, mainOf("sara"), 5, "phone") }, { false, "not_here" })
    eq((out("setGoal", OMAR, number, 5, "phone")), false)
    eq(W.flags, {})
    start({ goal = false })
    number = savings(SARA)
    eq({ out("setGoal", SARA, number, 9000, "phone") }, { false, "not_here" })
    eq(shown(SARA, number).goal, nil)
end)

--@ Who may write to whom

test("privacy: all, people they know, nobody", function()
    start()
    eq(out("getPrivacy", SARA), { ask = "all", envelope = "all" })
    eq(out("accepts", OMAR, "sara", "ask"), true)
    assert(out("setPrivacy", SARA, { ask = "none" }))
    eq(out("getPrivacy", SARA), { ask = "none", envelope = "all" })
    eq({ out("accepts", OMAR, "sara", "ask") }, { false, "not_wanted" })
    eq(out("accepts", OMAR, SARA, "envelope"), true)
    assert(out("setPrivacy", SARA, { ask = "known", envelope = "known" }))
    eq((out("accepts", OMAR, "sara", "ask")), false)
    assert(move(OMAR, "transfer", mainOf("omar"), 5, mainOf("sara")))
    eq((out("accepts", OMAR, "sara", "ask")), false, "paying somebody does not make you somebody they know")
    assert(move(SARA, "transfer", mainOf("sara"), 5, mainOf("omar")))
    eq(out("accepts", OMAR, "sara", "ask"), true)
    eq((out("accepts", MAY, "sara", "envelope")), false)
    assert(move(SARA, "favorite", mainOf("may"), ""))
    eq(out("accepts", MAY, "sara", "envelope"), true)
end)

test("privacy: it stays after a restart and holds for somebody who is not here", function()
    start()
    assert(out("setPrivacy", SARA, { envelope = "none" }))
    W.saveAll()
    boot()
    W.quit(SARA)
    W.run(500)
    eq({ out("accepts", OMAR, "sara", "envelope") }, { false, "not_wanted" })
    eq({ out("accepts", OMAR, "nobody", "envelope") }, { false, "bad_player" })
    eq({ out("accepts", OMAR, "omar", "mail") }, { false, "refused" })
    eq({ out("makeEnvelope", OMAR, mainOf("omar"), 100, { shares = 1, to = "sara" }) }, { false, "not_wanted" })
    eq({ out("makeEnvelope", OMAR, mainOf("omar"), 100, { shares = 1, to = "nobody" }) }, { false, "bad_player" })
    eq(bank(OMAR), 500000)
    assert(out("makeEnvelope", OMAR, mainOf("omar"), 100, { shares = 1, to = "may" }))
end)

test("privacy: from the settings of the main account, and only there", function()
    start()
    local main, number = mainOf("sara"), savings(SARA)
    eq({ shown(SARA, main).ask, shown(SARA, main).envelope, shown(SARA, number).ask }, { "all", "all" })
    assert(move(SARA, "settings", main, 1, "", 0, nil, 3, 2))
    eq({ shown(SARA, main).ask, shown(SARA, main).envelope }, { "none", "known" })
    eq((move(SARA, "settings", number, 1, "", 0, nil, 1, 1)), false)
    eq(#W.flags, 0)
    eq((move(SARA, "settings", main, 1, "", 0, nil, 9, 1)), false)
    eq({ #W.flags, shown(SARA, main).ask }, { 1, "none" })
end)

test("privacy: nothing to choose without a phone, and everybody is heard", function()
    start()
    assert(out("setPrivacy", SARA, { ask = "none" }))
    W.running.raven_phone = nil
    eq({ out("getPrivacy", SARA) }, { false, "not_here" })
    eq(out("accepts", OMAR, "sara", "ask"), true)
    eq(shown(SARA, mainOf("sara")).ask, nil)
    eq((move(SARA, "settings", mainOf("sara"), 1, "", 0, nil, 1, 1)), false)
    eq(out("getInfo", "phone").features.privacy, false)
    W.running.raven_phone = true
    eq((out("accepts", OMAR, "sara", "ask")), false, "the choice was kept")
    start({ privacy = { ask = "none", needs = false } })
    W.running.raven_phone = nil
    eq((out("accepts", OMAR, "sara", "ask")), false, "what the config says until they choose")
end)

test("privacy: a place that has it off neither shows nor saves it", function()
    start({ privacy = { needs = false } }, function(config)
        config.Channels.branch.features = { privacy = false }
    end)
    local main = mainOf("sara")
    eq(shown(SARA, main).ask, nil)
    eq((move(SARA, "settings", main, 1, "", 0, nil, 3, 3)), false)
    eq(out("getPrivacy", SARA), { ask = "all", envelope = "all" })
end)

test("privacy: saving something else leaves what the config says", function()
    start({ privacy = { needs = false } })
    assert(move(SARA, "settings", mainOf("sara"), 2, "", 0))
    for _, person in pairs(W.people) do
        eq({ person.ask or 0, person.envelope or 0 }, { 0, 0 })
    end
end)

--@ Receipts as items

local SLIP <const> = { slipItem = { item = "bank_slip", most = 3, days = 14 } }

local function paid(playerId, amount, to)
    local ok = move(playerId, "transfer", mainOf(NAMES[playerId]), amount, mainOf(to), "Thanks")
    assert(ok)
    for i = #W.history, 1, -1 do
        local row = W.history[i]
        if row.kind == KIND.transfer and row.amount == -amount then
            return row.id
        end
    end
end

local function use(playerId)
    W.sent = {}
    W.usable.bank_slip(playerId)
    W.run(500)
    local args = last(playerId, "raven_banking:slips")
    return args and BankWire.slips.unpackAll(args[1]) or {}
end

local function hand(from, to, count)
    W.players[from].items.bank_slip = W.players[from].items.bank_slip - count
    W.players[to].items.bank_slip = (W.players[to].items.bank_slip or 0) + count
    W.fire("esx:onGiveInventoryItem", from, to, "item_standard", "bank_slip", count)
    W.run(500)
end

test("slip item: printed, read, and without a whole number or a balance on it", function()
    start(SLIP)
    local mine, id = mainOf("sara"), paid(SARA, 700, "omar")
    assert(move(SARA, "print", mine, id))
    eq(W.players[SARA].items.bank_slip, 1)
    local slips = use(SARA)
    eq({ #slips, slips[1].id, slips[1].amount, slips[1].note, slips[1].fee }, { 1, id, -700, "Thanks" })
    assert(slips[1].number:find("x") and slips[1].other:find("x"), "half of the numbers is hidden")
    W.saveAll()
    boot(function(config)
        config.Features.slipItem = SLIP.slipItem
    end)
    W.players[SARA].items.bank_slip = 1
    eq(use(SARA)[1].id, id)
end)

test("slip item: only the own receipts, and only where there is a printer", function()
    start(SLIP)
    local id = paid(SARA, 700, "omar")
    eq((move(MAY, "print", mainOf("sara"), id)), false)
    eq((move(MAY, "print", mainOf("may"), id)), false)
    eq((move(SARA, "print", mainOf("sara"), "x")), false)
    eq((move(SARA, "print", mainOf("sara"), 5)), false)
    eq({ #W.slips, W.players[MAY].items.bank_slip }, { 0 })
    open(SARA, ATM)
    assert(move(SARA, "print", mainOf("sara"), id))
    start()
    id = paid(SARA, 700, "omar")
    eq((move(SARA, "print", mainOf("sara"), id)), false)
    eq(#W.slips, 0)
end)

test("slip item: no room for it, or the script says no", function()
    start(SLIP)
    local id = paid(SARA, 700, "omar")
    W.full = true
    eq((move(SARA, "print", mainOf("sara"), id)), false)
    assert(said(SARA, "slip_full"))
    eq(#W.slips, 0)
    W.full = nil
    Config.Hooks.WillPrint = function()
        return false, "refused"
    end
    eq((move(SARA, "print", mainOf("sara"), id)), false)
    eq({ #W.slips, W.players[SARA].items.bank_slip }, { 0 })
end)

test("slip item: a database that fails gives no item", function()
    for step = 1, 6 do
        start(SLIP)
        local id, mine = paid(SARA, 700, "omar"), mainOf("sara")
        W.failAt = W.steps + step
        local ok = move(SARA, "print", mine, id)
        eq(W.players[SARA].items.bank_slip or 0, ok and 1 or 0)
        eq(#W.slips, ok and 1 or 0, "step " .. step)
    end
end)

test("slip item: a row that came without its item is never read", function()
    start(SLIP)
    local mine, first, second = mainOf("sara"), paid(SARA, 700, "omar"), paid(SARA, 800, "omar")
    assert(move(SARA, "print", mine, first))
    W.run(1100)
    W.full = true
    local drop = Config.DatabaseDropSlip
    Config.DatabaseDropSlip = function()
        error("the database is away")
    end
    eq((move(SARA, "print", mine, second)), false)
    Config.DatabaseDropSlip = drop
    W.full = nil
    eq(use(SARA)[1].id, first)
    hand(SARA, MAY, 1)
    eq(use(MAY)[1].id, first)
end)

test("slip item: who holds two reads the last two, and handing one over hands over the newest", function()
    start(SLIP)
    local mine, ids = mainOf("sara"), {}
    for i = 1, 4 do
        ids[i] = paid(SARA, 100 * i, "omar")
        assert(move(SARA, "print", mine, ids[i]))
        W.run(1100)
    end
    eq(#W.slips, 3, "older ones than anybody can read are gone")
    local slips = use(SARA)
    eq({ #slips, slips[1].id, slips[3].id }, { 3, ids[4], ids[2] })
    hand(SARA, MAY, 1)
    eq({ #use(MAY), use(MAY)[1].id }, { 1, ids[4] })
    slips = use(SARA)
    eq({ #slips, slips[1].id }, { 2, ids[3] })
    hand(SARA, MAY, 2)
    eq({ use(MAY)[1].id, #use(MAY) }, { ids[3], 3 })
    W.fire("esx:onGiveInventoryItem", MAY, SARA, "item_standard", "bread", 3)
    W.fire("esx:onGiveInventoryItem", MAY, 99, "item_standard", "bank_slip", 1)
    W.fire("esx:onGiveInventoryItem", MAY, MAY, "item_standard", "bank_slip", 1)
    W.run(500)
    eq(#use(MAY), 3)
    eq(W.errors, {})
end)

test("slip item: too old, or one that did not come from the bank", function()
    start(SLIP)
    W.players[SARA].items.bank_slip = 1
    eq(use(SARA), {})
    assert(said(SARA, "slip_blank"))
    local id = paid(SARA, 700, "omar")
    assert(move(SARA, "print", mainOf("sara"), id))
    eq(#use(SARA), 1)
    W.run(15 * 86400000)
    W.said = {}
    eq(use(SARA), {})
    assert(said(SARA, "slip_blank"))
end)

test("slip item: a server without the item is told", function()
    local warned = 0
    local real = Console.warning
    start(SLIP, function()
        W.noItem = true
        Console.warning = function(part, text, item)
            warned = warned + (part == "config" and text:find("no such item") and item == "bank_slip" and 1 or 0)
        end
    end)
    W.run(70000)
    Console.warning = real
    eq(warned, 1)
end)
