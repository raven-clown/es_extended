load_module("raven_banking/tests/world.lua")

--@ Accounts with members and accounts of jobs: who may do what, and what somebody gets who asks for more than they have

local M, R, DOES, READS
local request = 0
local SARA <const>, OMAR <const>, MAY <const>, POLL <const>, KIM <const> = 1, 2, 3, 4, 5
local NAMES <const> = { "sara", "omar", "may", "poll", "kim" }

local function answerOf(number)
    for i = #W.sent, 1, -1 do
        local row = W.sent[i]
        if row.name == "raven_banking:answer" and row.args[1] == number then
            return table.unpack(row.args, 2, row.args.n)
        end
    end
end

local function send(event, playerId, what, ...)
    request = request + 1
    W.events[event](playerId, request, what, ...)
    W.run(3000)
    return answerOf(request)
end

local function move(playerId, action, ...)
    return send("raven_banking:move", playerId, assert(DOES[action], action), ...)
end

local function read(playerId, what, ...)
    return send("raven_banking:read", playerId, assert(READS[what], what), ...)
end

local function open(playerId, place)
    W.events["raven_banking:use"](playerId, place or 2, 1)
    W.run(200)
end

local function said(playerId, key)
    for _, row in ipairs(W.said) do
        if row.to == playerId and row.key == key then
            return row
        end
    end
end

--@ What the window of a player shows right now
local function shows(playerId)
    for i = #W.sent, 1, -1 do
        local row = W.sent[i]
        if row.to == playerId and (row.name == "raven_banking:show" or row.name == "raven_banking:accounts") then
            local at = row.name == "raven_banking:show" and 4 or 1
            return BankWire.accounts.unpackAll(row.args[at]), BankWire.invites.unpackAll(row.args[at + 2])
        end
    end
end

local function shown(playerId, number)
    for _, account in ipairs((shows(playerId))) do
        if account.number == number then
            return account
        end
    end
end

local function mainOf(name)
    return W.call(W.out.getAccount, "main:" .. name).number
end

local function balance(number)
    return W.call(W.out.getBalance, number)
end

local function kindOf(name)
    return BankAccounts.book.kind(name).index
end

local function mask(...)
    return R.of({ ... })
end

local function start(change)
    W.fresh()
    for _, name in ipairs(NAMES) do
        W.character(name, 10000, 100000)
    end
    W.boot(change)
    M, R, DOES, READS = BankMove, BankRights, BankWire.DOES, BankWire.READS
    for id, name in ipairs(NAMES) do
        W.enter(id, name)
    end
    W.run(1000)
    for id in ipairs(NAMES) do
        open(id)
    end
    W.said, W.flags = {}, {}
end

--@ An account of sara with 50000 in it
local function shared(kind)
    local ok, number = move(SARA, "open", kindOf(kind or "shared"), 1, "Boat")
    assert(ok, number)
    assert(W.call(W.out.add, number, 50000))
    return number
end

local function join(playerId, number, rights, once, day, days)
    local ok, why = move(SARA, "invite", number, tostring(mainOf(NAMES[playerId])), rights or 1, once or 0, day or 0, days or 0)
    assert(ok, why)
    ok, why = move(playerId, "answer", number, true)
    assert(ok, why)
end

local function clean()
    eq(W.errors, {})
    eq(W.wrong(), {})
end

--@ Members

test("an invitation has to be accepted, and shows up in the window", function()
    start()
    local number = shared()
    local ok, _, waits = move(SARA, "invite", number, tostring(mainOf("omar")), mask("see", "deposit"), 0, 0, 0)
    eq({ ok, waits }, { true, true })
    assert(said(OMAR, "invited_to"))
    eq(shown(OMAR, number), nil)
    local _, invites = shows(OMAR)
    eq({ #invites, invites[1].number, invites[1].name, invites[1].person }, { 1, number, "Boat", "sara B." })
    eq({ move(OMAR, "deposit", number, 100) }, { false, "not_yours", "error" })

    assert(move(OMAR, "answer", number, true))
    assert(said(SARA, "joined_yours"))
    local account = shown(OMAR, number)
    eq({ account.role, account.rights, account.balance, account.person }, { "member", mask("see", "deposit"), 50000, "sara B." })
    eq(#select(2, shows(OMAR)), 0)
    assert(move(OMAR, "deposit", number, 100))
    eq(balance(number), 50100)
    eq({ move(OMAR, "answer", number, true) }, { false, "invite_gone", "error" })
    clean()
end)

test("saying no, and answering too late", function()
    start()
    local number = shared()
    move(SARA, "invite", number, tostring(mainOf("omar")), 1, 0, 0, 0)
    assert(move(OMAR, "answer", number, false))
    assert(said(SARA, "declined_yours"))
    eq({ move(OMAR, "answer", number, true) }, { false, "invite_gone", "error" })
    move(SARA, "invite", number, tostring(mainOf("omar")), 1, 0, 0, 0)
    W.run(49 * 3600 * 1000)
    open(OMAR)
    eq(#select(2, shows(OMAR)), 0)
    eq({ move(OMAR, "answer", number, true) }, { false, "invite_gone", "error" })
    eq(#W.members, 1)
    clean()
end)

test("every right opens its own command and no other one", function()
    local commands = {
        { "deposit", { "deposit" }, function(number) return move(OMAR, "deposit", number, 10) end },
        { "withdraw", { "withdraw" }, function(number) return move(OMAR, "withdraw", number, 10) end },
        { "transfer", { "transfer" }, function(number) return move(OMAR, "transfer", number, 10, tostring(mainOf("may"))) end },
        { "settings", { "settings" }, function(number) return move(OMAR, "settings", number, 2, "New") end },
        { "log", { "history" }, function(number) return read(OMAR, "log", number) end },
        { "members", { "people" }, function(number) return read(OMAR, "members", number) end },
        { "invite", { "people" }, function(number) return move(OMAR, "invite", number, tostring(mainOf("poll")), 1, 0, 0, 0) end },
        { "member", { "people" }, function(number) return move(OMAR, "member", number, 3, 1, 0, 0) end },
        { "remove", { "people" }, function(number) return move(OMAR, "remove", number, 3) end },
        { "owner", {}, function(number) return move(OMAR, "owner", number, 3) end },
        { "close", {}, function(number) return move(OMAR, "close", number) end },
        { "grade", {}, function(number) return move(OMAR, "grade", number, 1, 1, 0, 0) end },
        { "keep", {}, function(number) return move(OMAR, "keep", number) end },
    }
    start()
    local number = shared()
    join(OMAR, number, 1)
    join(MAY, number, 1)
    for _, right in ipairs(R.LIST) do
        --@ people never comes alone, whoever has it can not give more than that
        assert(W.call(W.out.setMember, number, "omar", { rights = { right } }))
        assert(W.call(W.out.setMember, number, "may", { rights = { "see" } }))
        for _, command in ipairs(commands) do
            local need = command[2][1]
            if not (right == "people" and (command[1] == "invite" or command[1] == "member")) then
                local ok, why = command[3](number)
                eq(ok, need == right, ("%s with %s: %s"):format(command[1], right, tostring(why)))
            end
        end
    end
    eq({ move(OMAR, "invite", number, tostring(mainOf("poll")), 1, 0, 0, 0) }, { false, "no_right", "error" })
    eq(W.flags, {})
    clean()
end)

test("nobody gives more than they have", function()
    start()
    local number = shared("family")
    join(OMAR, number, mask("see", "withdraw", "people"), 500, 1000)
    join(MAY, number, mask("see"))
    local function invite(...)
        return select(2, move(OMAR, "invite", number, tostring(mainOf("poll")), ...))
    end
    eq(invite(mask("see", "history"), 0, 0, 0), "too_much")
    eq(invite(mask("see", "people"), 0, 0, 0), "too_much")
    eq(invite(mask("withdraw"), 0, 0, 0), "too_much_money")
    eq(invite(mask("withdraw"), 500, 2000, 0), "too_much_money")
    eq(invite(1 << 20, 0, 0, 0), "refused")
    eq(invite(-1, 0, 0, 0), "refused")
    eq(invite("7", 0, 0, 0), "refused")
    eq(invite(mask("withdraw"), -5, 0, 0), "refused")
    eq(invite(mask("withdraw"), 500, 1000, 9999), "refused")
    assert(move(OMAR, "invite", number, tostring(mainOf("poll")), mask("withdraw"), 500, 1000, 0))
    eq(select(2, move(OMAR, "member", number, 3, mask("see", "transfer"), 100, 100)), "too_much")
    --@ Neither the owner, nor themselves, nor somebody else who looks after the account
    eq(select(2, move(OMAR, "member", number, 2, mask("see"), 0, 0)), "no_right")
    eq(select(2, move(OMAR, "remove", number, 1)), "member_gone")
    assert(move(SARA, "member", number, 3, mask("see", "people"), 0, 0))
    eq(select(2, move(OMAR, "remove", number, 3)), "no_right")
    clean()
end)

test("an end that comes sooner than what somebody gives", function()
    start()
    local number = shared()
    join(OMAR, number, mask("see", "people"), 0, 0, 2)
    assert(move(OMAR, "invite", number, tostring(mainOf("may")), mask("see"), 0, 0, 30))
    eq(W.members[2].till, W.members[1].till)
    assert(move(MAY, "answer", number, true))
    W.run(3 * 86400 * 1000)
    open(OMAR)
    open(MAY)
    eq({ shown(OMAR, number), shown(MAY, number) }, {})
    eq(select(2, read(OMAR, "history", number)), "not_yours")
    clean()
end)

test("limits of a person count withdrawals and transfers together, over every channel", function()
    start()
    local number = shared()
    join(OMAR, number, mask("withdraw", "transfer"), 600, 1000)
    eq({ move(OMAR, "withdraw", number, 601) }, { false, "most", "error", 600 })
    assert(move(OMAR, "withdraw", number, 600))
    eq({ move(OMAR, "transfer", number, 500, tostring(mainOf("may"))) }, { false, "day", "error", 400 })
    assert(move(OMAR, "transfer", number, 400, tostring(mainOf("may"))))
    open(OMAR, 1)
    eq({ move(OMAR, "withdraw", number, 100) }, { false, "day_over", "error", 1000 })
    assert(move(SARA, "withdraw", number, 5000))
    W.run(86400 * 1000)
    open(OMAR)
    assert(move(OMAR, "withdraw", number, 100))
    clean()
end)

test("without the right to see it, nothing says how much there is", function()
    start()
    local number = shared()
    join(OMAR, number, mask("withdraw", "deposit"))
    eq(shown(OMAR, number).balance, nil)
    eq(select(2, move(OMAR, "withdraw", number, 60000)), "ask_owner")
    move(SARA, "withdraw", number, 77)
    move(OMAR, "deposit", number, 5)
    local ok, rows, _, days = read(OMAR, "history", number)
    rows = BankWire.history.unpackAll(rows)
    eq({ ok, #rows, rows[1].amount, rows[1].after, days }, { true, 1, 5, nil, nil })
    eq(shown(OMAR, number).balance, nil)
    clean()
end)

test("whoever is thrown out while the window is open is out at once", function()
    start()
    local number = shared()
    join(OMAR, number, mask("see", "withdraw"))
    assert(move(OMAR, "withdraw", number, 100))
    assert(move(SARA, "remove", number, 2))
    assert(said(OMAR, "removed_from"))
    eq(shown(OMAR, number), nil)
    eq(select(2, move(OMAR, "withdraw", number, 100)), "not_yours")
    eq(balance(number), 49900)
    clean()
end)

test("others who have the account open see what changed", function()
    start()
    local number = shared()
    join(OMAR, number, mask("see", "withdraw"))
    move(SARA, "withdraw", number, 1000)
    eq(shown(OMAR, number).balance, 49000)
    move(OMAR, "withdraw", number, 1000)
    eq(shown(SARA, number).balance, 48000)
    move(MAY, "transfer", mainOf("may"), 500, tostring(number))
    eq({ shown(SARA, number).balance, shown(OMAR, number).balance }, { 48500, 48500 })
    assert(said(SARA, "received"))
end)

test("a notice when a lot was taken out", function()
    start()
    local number = shared()
    join(OMAR, number, mask("see", "withdraw"))
    assert(move(SARA, "settings", number, 1, "Boat", 1000))
    eq(shown(SARA, number).notice, 1000)
    eq(shown(OMAR, number).notice, nil)
    move(OMAR, "withdraw", number, 999)
    eq(said(SARA, "taken"), nil)
    move(OMAR, "withdraw", number, 1000)
    eq(said(SARA, "taken").args, { "omar B.", 1000, "Boat" })
    eq(select(2, move(SARA, "settings", number, 1, "Boat", -1)), "refused")
end)

test("an account is only so big, and people are only in so many", function()
    start(function(config)
        config.Accounts.shared.share.most = 3
        config.Accounts.shared.share.perPlayer = 1
    end)
    local number = shared()
    join(OMAR, number)
    move(SARA, "invite", number, tostring(mainOf("may")), 1, 0, 0, 0)
    eq(select(2, move(SARA, "invite", number, tostring(mainOf("poll")), 1, 0, 0, 0)), "members_full")
    eq(select(2, move(SARA, "invite", number, tostring(mainOf("may")), 1, 0, 0, 0)), "member_already")
    eq(select(2, move(SARA, "invite", number, tostring(mainOf("sara")), 1, 0, 0, 0)), "member_already")
    eq(select(2, move(OMAR, "open", kindOf("shared"), 1, "Mine")), "joined_most")
    assert(move(MAY, "open", kindOf("shared"), 1, "Mine"))
    eq(select(2, move(MAY, "answer", number, true)), "joined_most")
    eq(select(2, move(SARA, "open", kindOf("shared"), 1, "Two")), "joined_most")
    clean()
end)

test("without a question when the config says so", function()
    start(function(config)
        config.Accounts.shared.share.ask = false
    end)
    local number = shared()
    local ok, _, waits = move(SARA, "invite", number, tostring(mainOf("omar")), 1, 0, 0, 0)
    eq({ ok, waits }, { true, false })
    assert(said(OMAR, "added_to"))
    assert(shown(OMAR, number))
end)

test("leaving, and giving the account to somebody else", function()
    start()
    local number = shared()
    join(OMAR, number, mask("see"))
    join(MAY, number, mask("see"))
    eq(select(2, move(SARA, "leave", number)), "refused")
    assert(move(MAY, "leave", number))
    eq(shown(MAY, number), nil)
    assert(said(SARA, "left_yours"))
    eq(select(2, move(SARA, "owner", number, 3)), "member_gone")
    assert(move(SARA, "owner", number, 2))
    assert(said(OMAR, "owner_now"))
    eq({ shown(OMAR, number).role, shown(SARA, number).role }, { nil, "member" })
    assert(move(OMAR, "remove", number, 1))
    eq(shown(SARA, number), nil)
    assert(move(OMAR, "close", number))
    eq(W.players[2].bank, 150000)
    eq(#W.members, 0)
    clean()
end)

test("nobody gets an account they could not have themselves", function()
    start()
    local number = shared()
    join(OMAR, number)
    for _ = 1, 2 do
        assert(move(OMAR, "open", kindOf("shared"), 1, "Mine"))
    end
    eq(select(2, move(SARA, "owner", number, 2)), "their_most")
end)

--@ Accounts of two

test("closing an account of two needs both, and both get half", function()
    start()
    local number = shared("couple")
    join(OMAR, number)
    assert(move(OMAR, "withdraw", number, 9999))
    local before = W.total()
    eq({ shown(OMAR, number).role, shown(OMAR, number).rights }, { "partner", R.ALL })
    eq(select(2, move(SARA, "remove", number, 2)), "partner_stays")
    eq(select(2, move(SARA, "owner", number, 2)), "no_right")
    eq(select(2, move(OMAR, "member", number, 1, 1, 0, 0)), "refused")
    local ok, _, waits = move(SARA, "close", number)
    eq({ ok, waits, balance(number) }, { true, true, 40001 })
    assert(said(OMAR, "close_asked"))
    eq({ shown(SARA, number).closing, shown(OMAR, number).closing }, { "mine", "theirs" })
    eq(shown(OMAR, number).person, "sara B.")
    eq(select(2, move(SARA, "close", number)), "close_waits")
    assert(move(OMAR, "keep", number))
    eq(shown(SARA, number).closing, nil)
    assert(move(SARA, "close", number))
    local sara, omar = W.players[1].bank, W.players[2].bank
    assert(move(OMAR, "close", number))
    W.run(5000)
    eq({ W.players[1].bank - sara, W.players[2].bank - omar }, { 20000, 20001 })
    eq({ balance(number), W.total(), #W.members }, { nil, before, 0 })
    clean()
end)

test("somebody who never answers does not hold the account forever", function()
    start()
    local number = shared("couple")
    join(OMAR, number)
    assert(move(SARA, "close", number))
    W.quit(2)
    W.run(8 * 86400 * 1000)
    open(SARA)
    eq(shown(SARA, number).closing, "ready")
    assert(move(SARA, "close", number))
    eq(W.players[1].bank, 100000 - 5000 + 25000)
    W.enter(2, "omar")
    W.run(5000)
    eq(W.players[2].bank, 125000)
    clean()
end)

test("closing that stopped in the middle does not pay anybody twice", function()
    for step = 1, 60 do
        start()
        local number = shared("couple")
        join(OMAR, number)
        assert(move(SARA, "close", number))
        W.failAt = W.steps + step
        move(OMAR, "close", number)
        W.failAt = nil
        W.run(200000)
        if balance(number) then
            open(OMAR)
            open(SARA)
            move(OMAR, "close", number)
            if balance(number) then
                move(SARA, "close", number)
                move(OMAR, "close", number)
            end
            W.run(200000)
        end
        eq({ balance(number), W.players[1].bank, W.players[2].bank }, { nil, 120000, 125000 }, "step " .. step)
        eq(W.wrong(), {})
    end
end)

--@ Jobs

local function police(playerId, grade, duty)
    W.hire(playerId, "police", grade, duty)
    W.run(500)
end

test("every job in the config has one account, also after a restart", function()
    start()
    local number = W.call(W.out.getAccount, "job:police").number
    W.saveAll()
    W.boot()
    W.run(1000)
    eq(W.call(W.out.getAccount, "job:police").number, number)
    local count = 0
    for _, row in ipairs(W.accounts) do
        count = count + (row.kind == "agency" and 1 or 0)
    end
    eq(count, W.agencies())
    eq({ W.call(W.out.close, number) }, { true, number })
end)

test("a script pays somebody from the account of the council, once for each reference", function()
    start()
    local before = W.call(W.out.getBalance, "main:omar")
    eq(W.call(W.out.getBalance, "job:council"), 0)
    eq({ W.call(W.out.transfer, "job:council", "main:omar", 4000, { ref = "pay:1", note = "Wage" }) }, { false, "no_money" })
    assert(W.call(W.out.add, "job:council", 10000))
    for _ = 1, 2 do
        assert(W.call(W.out.transfer, "job:council", "main:omar", 4000, { ref = "pay:1", note = "Wage" }))
    end
    eq({ W.call(W.out.getBalance, "job:council"), W.call(W.out.getBalance, "main:omar") - before }, { 6000, 4000 })
    clean()
end)

test("the grade says what somebody may do, and the job comes and goes at once", function()
    start()
    local number = W.call(W.out.getAccount, "job:police").number
    assert(W.call(W.out.add, number, 500000))
    eq(shown(OMAR, number), nil)
    police(OMAR, 0)
    eq({ shown(OMAR, number).role, shown(OMAR, number).balance }, { "job", nil })
    eq(select(2, move(OMAR, "withdraw", number, 10)), "no_right")
    police(OMAR, 3)
    eq({ shown(OMAR, number).balance, shown(OMAR, number).once, shown(OMAR, number).person }, { 500000, 50000, "Police" })
    eq(select(2, move(OMAR, "withdraw", number, 50001)), "most")
    assert(move(OMAR, "withdraw", number, 50000))
    police(OMAR, 3, false)
    eq(select(2, move(OMAR, "withdraw", number, 10)), "off_duty")
    assert(move(OMAR, "deposit", number, 10))
    W.players[OMAR].job = "none"
    eq(select(2, move(OMAR, "withdraw", number, 10)), "not_yours")
    eq(shown(OMAR, number), nil)
    clean()
end)

test("the boss changes what grades may do, not above the config and not their own", function()
    start(function(config)
        config.Accounts.agency.jobs.police.give = "spend"
    end)
    local number = W.call(W.out.getAccount, "job:police").number
    assert(W.call(W.out.add, number, 500000))
    police(SARA, 4)
    police(OMAR, 1)
    police(MAY, 3)
    eq(select(2, move(MAY, "grade", number, 1, 1, 0, 0)), "no_right")
    eq(select(2, move(SARA, "grade", number, 4, 1, 0, 0)), "no_right")
    eq(select(2, move(SARA, "grade", number, 77, 1, 0, 0)), "no_right")
    eq(select(2, move(SARA, "grade", number, 1, mask("settings"), 0, 0)), "too_much")
    eq(select(2, move(SARA, "grade", number, 1, mask("people"), 0, 0)), "too_much")
    assert(move(SARA, "grade", number, 1, mask("see", "withdraw"), 200, 300))
    W.run(500)
    eq({ shown(OMAR, number).rights, shown(OMAR, number).day }, { mask("see", "withdraw"), 300 })
    assert(move(OMAR, "withdraw", number, 200))
    assert(move(SARA, "grade", number, 1, 0, 0, 0))
    eq(shown(OMAR, number), nil)
    local ok, rows, grades = read(SARA, "members", number)
    grades = BankWire.grades.unpackAll(grades)
    eq({ ok, #grades, grades[2].rights, grades[2].fixed, grades[5].fixed }, { true, 5, 0, nil, true })
    rows = BankWire.members.unpackAll(rows)
    eq({ #rows, rows[1].person, rows[1].out, rows[1].role }, { 1, "omar B.", 200, nil })
    clean()
end)

test("a colleague is added without a question and loses it with the job, somebody else keeps it", function()
    start()
    local number = W.call(W.out.getAccount, "job:police").number
    assert(W.call(W.out.add, number, 500000))
    police(SARA, 4)
    police(OMAR, 0)
    local ok, _, waits = move(SARA, "invite", number, tostring(mainOf("omar")), mask("see", "withdraw"), 100, 0, 0)
    eq({ ok, waits }, { true, false })
    assert(move(OMAR, "withdraw", number, 100))
    assert(move(SARA, "invite", number, tostring(mainOf("may")), mask("see"), 0, 0, 0))
    assert(move(MAY, "answer", number, true))
    eq(shown(MAY, number).role, "member")
    W.hire(OMAR, "none", 0)
    W.run(500)
    eq(shown(OMAR, number), nil)
    police(OMAR, 0)
    eq(shown(OMAR, number).rights, mask("deposit"))
    assert(shown(MAY, number))
    assert(move(MAY, "leave", number))
    clean()
end)

test("a second account of the job, and closing it", function()
    start()
    local first = W.call(W.out.getAccount, "job:police").number
    eq(select(2, move(SARA, "open", kindOf("agency"), 1, "Fund")), "no_access")
    police(SARA, 4)
    police(OMAR, 3)
    eq(select(2, move(OMAR, "open", kindOf("agency"), 1, "Fund")), "no_access")
    local ok, number = move(SARA, "open", kindOf("agency"), 1, "Fund")
    assert(ok, number)
    assert(W.call(W.out.add, number, 700))
    assert(move(SARA, "open", kindOf("agency"), 1, "Third"))
    eq(select(2, move(SARA, "open", kindOf("agency"), 1, "Fourth")), "kind_most")
    eq(select(2, move(SARA, "close", first)), "account_job")
    eq(select(2, move(OMAR, "close", number)), "no_right")
    assert(move(SARA, "close", number))
    eq({ balance(first), balance(number) }, { 700, nil })
    clean()
end)

--@ Switches

test("a feature that is off is refused, whatever the window sends", function()
    start(function(config)
        config.Features.share = false
        config.Features.agency = false
        config.Features.playerId = false
        config.Features.nearby = false
        config.Features.recent = false
    end)
    police(SARA, 4)
    eq(select(2, move(SARA, "open", kindOf("shared"), 1, "Boat")), "no_access")
    eq(select(2, move(SARA, "open", kindOf("agency"), 1, "Boat")), "no_access")
    eq(#shows(SARA), 1)
    eq(select(2, read(SARA, "player", 2)), "not_here")
    local ok, near, recent = read(SARA, "people")
    eq({ ok, #near, #recent }, { true, 0, 0 })
    eq(select(2, move(SARA, "answer", 1, true)), "not_here")
end)

test("a member of an account whose sharing was turned off is out, the owner is not", function()
    start()
    local number = shared()
    join(OMAR, number, mask("see", "withdraw"))
    W.saveAll()
    W.boot(function(config)
        config.Features.share = false
    end)
    W.enter(SARA, "sara")
    W.enter(OMAR, "omar")
    W.run(1000)
    open(SARA)
    open(OMAR)
    eq(shown(OMAR, number), nil)
    assert(move(SARA, "withdraw", number, 10))
    eq(select(2, move(OMAR, "withdraw", number, 10)), "not_yours")
end)

test("nothing about members at a place without it", function()
    start()
    local number = shared()
    open(SARA, 1)
    eq(select(2, read(SARA, "members", number)), "not_here")
    eq(select(2, move(SARA, "invite", number, tostring(mainOf("omar")), 1, 0, 0, 0)), "not_here")
    eq(select(2, move(SARA, "leave", number)), "not_here")
end)

test("typing numbers can be off while the lists still work", function()
    start(function(config)
        config.Features.number = false
    end)
    local own = mainOf("sara")
    eq(select(2, read(SARA, "number", tostring(mainOf("omar")))), "not_here")
    eq(select(2, move(SARA, "transfer", own, 10, tostring(mainOf("omar")))), "not_here")
    assert(read(SARA, "player", 2))
    assert(move(SARA, "transfer", own, 10, tostring(mainOf("omar"))))
    W.players[4].coords = vector3(500.0, 0.0, 0.0)
    assert(read(SARA, "people"))
    assert(move(SARA, "transfer", own, 10, tostring(mainOf("may"))))
    eq(select(2, move(SARA, "transfer", own, 10, tostring(mainOf("poll")))), "not_here")
end)

--@ By the id of a player

test("the id of a player gives a name and a number, wrong ones count", function()
    start()
    eq({ read(SARA, "player", 2) }, { true, mainOf("omar"), "omar B.", 2 })
    eq(select(2, read(SARA, "player", 1)), "bad_player")
    for id = 100, 108 do
        eq(select(2, read(SARA, "player", id)), "bad_player")
    end
    eq(select(2, read(SARA, "player", 2)), "wrong_numbers")
    eq(select(2, read(OMAR, "player", "2")), "refused")
    eq(#W.flags, 1)
end)

test("how far away the player may be, and what is said about them", function()
    start(function(config)
        config.Features.playerId = { distance = 10.0, name = false }
    end)
    eq({ read(SARA, "player", 2) }, { true, mainOf("omar"), "", 2 })
    W.players[2].coords = vector3(20.0, 0.0, 0.0)
    eq(select(2, read(SARA, "player", 2)), "bad_player")
    W.players[2].coords, W.players[2].bucket = vector3(0.0, 0.0, 0.0), 3
    eq(select(2, read(SARA, "player", 2)), "bad_player")
end)

--@ Freezing

test("money comes into a frozen account but does not leave it", function()
    start()
    local number = shared()
    join(OMAR, number, mask("see", "withdraw"))
    W.commands.bankfreeze(MAY, { tostring(number), "Tax", "debt" })
    W.run(500)
    eq(W.said[#W.said].key, "no_access")
    W.aces[MAY] = "command.bankfreeze"
    W.commands.bankfreeze(MAY, { tostring(number), "Tax", "debt" })
    W.run(1500)
    eq({ shown(SARA, number).frozen, shown(OMAR, number).frozen }, { "Tax debt", "Tax debt" })
    assert(said(SARA, "frozen_now"))
    eq(select(2, move(SARA, "withdraw", number, 10)), "frozen")
    eq(select(2, move(OMAR, "withdraw", number, 10)), "frozen")
    eq(select(2, move(SARA, "transfer", number, 10, tostring(mainOf("omar")))), "frozen")
    eq(select(2, move(SARA, "close", number)), "frozen")
    assert(move(SARA, "deposit", number, 10))
    eq(W.call(W.out.can, "sara", number, "withdraw"), false)
    assert(W.call(W.out.remove, number, 10))
    assert(W.call(W.out.freeze, number, false))
    assert(move(OMAR, "withdraw", number, 10))
    clean()
end)

test("freezing a player by their id holds their main account, also after a restart", function()
    start(function(config)
        config.Freeze.jobs = { police = 3 }
    end)
    police(MAY, 2)
    W.commands.bankfreeze(MAY, { "1" })
    W.run(500)
    assert(move(SARA, "withdraw", mainOf("sara"), 10))
    police(MAY, 3, false)
    W.commands.bankfreeze(MAY, { "1" })
    W.run(500)
    assert(move(SARA, "withdraw", mainOf("sara"), 10))
    police(MAY, 3)
    W.commands.bankfreeze(MAY, { "1" })
    W.run(500)
    eq(select(2, move(SARA, "withdraw", mainOf("sara"), 10)), "frozen")
    eq(select(2, move(SARA, "open", kindOf("shared"), 1, "Boat")), "frozen")
    W.saveAll()
    W.boot()
    W.enter(SARA, "sara")
    W.run(1000)
    open(SARA)
    eq(select(2, move(SARA, "withdraw", mainOf("sara"), 10)), "frozen")
    W.commands.bankunfreeze(0, { "1" })
    W.run(500)
    assert(move(SARA, "withdraw", mainOf("sara"), 10))
    clean()
end)

--@ For other scripts

test("other scripts ask who may do what", function()
    start()
    local number = shared()
    assert(W.call(W.out.setMember, number, 2, { set = "spend", once = 300 }))
    eq({ W.call(W.out.can, 2, number, "withdraw") }, { true, 300 })
    eq(W.call(W.out.can, "omar", number, "people"), false)
    eq(W.call(W.out.can, "omar", number, "nonsense"), false)
    eq(W.call(W.out.can, 1, number, "people"), true)
    police(MAY, 4)
    eq(W.call(W.out.can, 3, "job:police", "people"), true)
    eq(W.call(W.out.can, 1, "job:police", "deposit"), false)
    eq({ W.call(W.out.setMember, number, "omar", { set = "nope" }) }, { false, "refused" })
    eq({ W.call(W.out.setMember, number, "sara") }, { false, "no_access" })
    assert(W.call(W.out.removeMember, number, "omar"))
    eq(W.call(W.out.can, 2, number, "withdraw"), false)
    eq({ W.call(W.out.removeMember, number, "omar") }, { false, "member_gone" })
end)

test("what happened to the account besides money can be read", function()
    start()
    local number = shared()
    join(OMAR, number, mask("see", "history"))
    move(SARA, "member", number, 2, mask("history"), 0, 0)
    local ok, rows = read(OMAR, "log", number)
    rows = BankWire.log.unpackAll(rows)
    eq(ok, true)
    local kinds = {}
    for i, row in ipairs(rows) do
        kinds[i] = M.DEEDS[row.kind]
    end
    eq(kinds, { "changed", "joined", "invited", "opened" })
    eq({ rows[1].who, rows[1].person, rows[1].rights }, { "sara B.", 0, mask("history") })
end)

--@ More than one at a time

--@ Everybody sends before anybody gets an answer
local function together(...)
    local sent = {}
    for i, call in ipairs({ ... }) do
        request = request + 1
        sent[i] = request
        W.events["raven_banking:move"](call[1], request, DOES[call[2]], table.unpack(call, 3))
    end
    return function()
        W.run(5000)
        local out = {}
        for i, id in ipairs(sent) do
            out[i] = { answerOf(id) }
        end
        return out
    end
end

test("the limit of an account and a day counts for everybody in it together", function()
    start(function(config)
        config.Channels.branch.withdraw = { day = 1000 }
    end)
    local number = shared()
    join(OMAR, number, mask("withdraw"))
    local answers = together({ SARA, "withdraw", number, 1000 }, { OMAR, "withdraw", number, 1000 })()
    eq({ answers[1][1], answers[2][1], balance(number) }, { true, false, 49000 })
    eq({ answers[2][2], answers[2][4] }, { "day_over", 1000 })
    clean()
end)

test("nothing leaves any more once freezing or removing somebody is done", function()
    for _, what in ipairs({ "freeze", "remove", "boss" }) do
        for wait = 0, 30, 3 do
            start()
            local number, at = shared(), nil
            for id = OMAR, KIM do
                join(id, number, mask("withdraw"))
            end
            local wants = {}
            for id = OMAR, KIM do
                wants[#wants + 1] = { id, "withdraw", number, 1000 }
            end
            local answers = together(table.unpack(wants))
            W.run(wait)
            if what == "boss" then
                request = request + 1
                W.events["raven_banking:move"](SARA, request, DOES.remove, number, KIM)
                answers()
                assert((answerOf(request)))
                eq(select(2, move(KIM, "withdraw", number, 1000)), "not_yours")
            else
                CreateThread(function()
                    if what == "freeze" then
                        assert(W.out.freeze(number, "Tax"))
                    else
                        assert(W.out.removeMember(number, "kim"))
                        assert(W.out.removeMember(number, "poll"))
                        assert(W.out.removeMember(number, "may"))
                        assert(W.out.removeMember(number, "omar"))
                    end
                    for _, row in ipairs(W.accounts) do
                        at = row.number == number and row.balance or at
                    end
                end)
                answers()
                eq(balance(number), at, ("%s after %d"):format(what, wait))
            end
            clean()
        end
    end
end)

test("an account does not close while it is being frozen", function()
    for wait = 0, 16, 2 do
        start()
        local number, state = shared(), nil
        local answers = together({ SARA, "close", number })
        W.run(wait)
        CreateThread(function()
            W.out.freeze(number, "Tax")
            state = balance(number)
        end)
        local ok = answers()[1][1]
        eq(balance(number), state, "after " .. wait)
        eq(ok, state == nil, "after " .. wait)
    end
end)

test("an account that was kept after half of it was paid out is shared fairly later", function()
    for _, kept in ipairs({ true, false }) do
        local found = false
        for step = 1, 80 do
            start()
            local number = shared("couple")
            join(OMAR, number)
            assert(move(SARA, "close", number))
            W.failAt = W.steps + step
            move(OMAR, "close", number)
            W.failAt = nil
            W.run(200000)
            if balance(number) == 25000 then
                found = true
                open(OMAR)
                open(SARA)
                if kept then
                    assert(move(SARA, "keep", number))
                end
                assert(W.call(W.out.add, number, 975000))
                local sara, omar = W.players[1].bank, W.players[2].bank
                if kept then
                    assert(move(SARA, "close", number))
                end
                assert(move(OMAR, "close", number))
                W.run(200000)
                sara, omar = W.players[1].bank - sara, W.players[2].bank - omar
                eq({ sara, omar }, kept and { 500000, 500000 } or { 487500, 512500 }, "step " .. step)
                eq({ balance(number), W.wrong() }, { nil, {} })
            end
        end
        assert(found)
    end
end)

test("a script that takes one of two out ends their wish to close it", function()
    start()
    local number = shared("couple")
    join(OMAR, number)
    assert(move(OMAR, "close", number))
    assert(W.call(W.out.removeMember, number, "omar"))
    join(MAY, number)
    local ok, _, waits = move(MAY, "close", number)
    eq({ ok, waits, balance(number) }, { true, true, 50000 })
    clean()
end)

test("a script and an invitation do not make three out of two", function()
    start()
    local number = shared("couple")
    assert(move(SARA, "invite", number, tostring(mainOf("omar")), 1, 0, 0, 0))
    eq(select(2, W.call(W.out.setMember, number, "may")), "members_full")
    assert(W.call(W.out.setMember, number, "omar"))
    eq({ #W.members, shown(SARA, number) ~= nil }, { 1, true })

    start(function(config)
        config.Accounts.shared.share.most = 3
    end)
    number = shared()
    assert(move(SARA, "invite", number, tostring(mainOf("omar")), 1, 0, 0, 0))
    assert(W.call(W.out.setMember, number, "may"))
    assert(W.call(W.out.setMember, number, "poll"))
    eq(select(2, move(OMAR, "answer", number, true)), "members_full")
end)

test("whoever comes after somebody who left shares from the start", function()
    local found = false
    for step = 1, 60 do
        start(function(config)
            config.Accounts.couple.close = { both = false, split = true }
        end)
        local number = shared("couple")
        join(OMAR, number)
        W.failAt = W.steps + step
        move(SARA, "close", number)
        W.failAt = nil
        W.run(200000)
        if balance(number) == 25000 then
            found = true
            open(SARA)
            open(OMAR)
            assert(move(OMAR, "leave", number))
            join(MAY, number)
            assert(W.call(W.out.add, number, 75000))
            local sara, may = W.players[1].bank, W.players[3].bank
            assert(move(SARA, "close", number))
            W.run(200000)
            eq({ W.players[1].bank - sara, W.players[3].bank - may }, { 50000, 50000 }, "step " .. step)
        end
    end
    assert(found)
end)

test("agreeing to close and keeping it at the same moment: one of them wins", function()
    for wait = 0, 30, 3 do
        start()
        local number = shared("couple")
        join(OMAR, number)
        assert(move(SARA, "close", number))
        local agrees = together({ OMAR, "close", number })
        W.run(wait)
        local keeps = together({ SARA, "keep", number })
        local kept = keeps()[1][1]
        agrees()
        eq(kept, balance(number) ~= nil, "after " .. wait)
        clean()
    end
end)

test("an account that is closed is never told to be open", function()
    local lost = 0
    for step = 1, 60 do
        start()
        local number = shared()
        local before = W.steps
        W.failAt, W.failHow = W.steps + step, "after"
        local ok = move(SARA, "close", number)
        lost = lost + (W.steps >= before + step and not balance(number) and ok and 1 or 0)
        W.failAt, W.failHow = nil, nil
        if balance(number) == nil then
            eq(ok, true, "step " .. step)
        end
    end
    assert(lost > 0)
end)

test("others hear about a member who is out and about a new account of the job", function()
    start()
    local number = shared()
    join(OMAR, number, mask("see", "people"))
    join(MAY, number, mask("see"))
    W.run(2000)
    local before = #W.sent
    assert(move(OMAR, "remove", number, 3))
    local told = false
    for i = before + 1, #W.sent do
        told = told or W.sent[i].to == SARA and W.sent[i].name == "raven_banking:accounts"
    end
    eq(told, true)

    start(function(config)
        config.Accounts.agency.jobs.police.most = 2
    end)
    police(SARA, 4)
    police(OMAR, 4)
    local ok, second = move(SARA, "open", kindOf("agency"), 1, "Cars")
    assert(ok, second)
    assert(shown(OMAR, second))
end)

--@ Places

test("what happened and the wish to close need a place that has them", function()
    start()
    local number = shared("couple")
    join(OMAR, number)
    assert(move(SARA, "close", number))
    open(OMAR, 1)
    eq(select(2, read(OMAR, "log", number)), "not_here")
    eq(select(2, move(OMAR, "keep", number)), "not_here")
    eq(shown(OMAR, number).closing, "theirs")
end)

test("a player found without a name has none when the number is asked for either", function()
    start(function(config)
        config.Features.playerId = { distance = false, name = false }
        config.Features.number = false
    end)
    local own = mainOf("omar")
    eq({ read(SARA, "player", 2) }, { true, own, "", 2 })
    eq({ read(SARA, "number", tostring(own)) }, { true, own, "" })
    assert(read(SARA, "people"))
    eq({ read(SARA, "number", tostring(own)) }, { true, own, "omar B." })
end)

test("a notice that is too large is a mistake, nothing else", function()
    start()
    local number = shared()
    eq(select(2, move(SARA, "settings", number, 1, "Boat", 2000000000)), "bad_amount")
    eq(#W.flags, 0)
    eq(select(2, move(SARA, "settings", number, 1, "Boat", -1)), "refused")
    eq(#W.flags, 1)
end)

test("many changes in a moment reach the others once", function()
    start()
    local number = W.call(W.out.getAccount, "job:police").number
    for id = SARA, KIM do
        police(id, id == SARA and 4 or 3)
    end
    W.run(2000)
    local before = #W.sent
    for _ = 1, 4 do
        request = request + 1
        W.events["raven_banking:move"](OMAR, request, DOES.deposit, number, 10)
        W.run(150)
    end
    W.run(3000)
    local pushes = 0
    for i = before + 1, #W.sent do
        pushes = pushes + (W.sent[i].to == SARA and W.sent[i].name == "raven_banking:accounts" and 1 or 0)
    end
    eq({ pushes, shown(SARA, number).balance }, { 1, 40 })
    clean()
end)
