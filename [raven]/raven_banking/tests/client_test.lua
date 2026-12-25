local world

local V = {}
V.__index = V
V.__sub = function(a, b)
    return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V)
end
V.__len = function(a)
    return math.sqrt(a.x * a.x + a.y * a.y + a.z * a.z)
end
function vector3(x, y, z)
    return setmetatable({ x = x, y = y, z = z }, V)
end

function GetCurrentResourceName() return "raven_banking" end
function GetInvokingResource() return world.caller end
function AddEventHandler(name, fn)
    local before = world.handlers[name]
    world.handlers[name] = before and function(...)
        before(...)
        fn(...)
    end or fn
end
function RegisterNetEvent(name, fn) AddEventHandler(name, fn) end
function TriggerServerEvent(name, ...) world.sent[#world.sent + 1] = table.pack(name, ...) end
function CreateThread() end
function SetTimeout(_, fn) world.late[#world.late + 1] = fn end
function Wait() end
function GetGameTimer() return 0 end
function SendNUIMessage(message) world.page[#world.page + 1] = message end
function SetNuiFocus(on) world.focus = on end
function RegisterNUICallback(name, fn)
    world.nui[name] = function(data)
        local box = {}
        fn(data, function(value)
            box.count, box.value = (box.count or 0) + 1, value
        end)
        return box
    end
end
function PlayerPedId() return 1 end
function GetHashKey(name) return name end
function GetGamePool() return world.objects end
function GetEntityModel(entity) return entity.model end
function GetEntityCoords(entity) return entity == 1 and vector3(0.0, 0.0, 0.0) or entity.coords end
function AddStateBagChangeHandler(_, _, fn) world.bag = fn end

local function boot(change)
    world = { handlers = {}, sent = {}, late = {}, page = {}, nui = {}, out = {}, points = {}, notes = {}, objects = {}, gone = {} }
    GlobalState = {}
    exports = setmetatable({}, { __call = function(_, name, fn) world.out[name] = fn end })
    Config = nil
    for _, file in ipairs({ "shared/domain/notice", "shared/domain/row", "shared/domain/things", "adapters/hooks" }) do
        load_module("raven_lib/" .. file .. ".lua")
    end
    for _, file in ipairs({ "general", "locale", "events", "features", "rights", "accounts", "channels" }) do
        load_module("raven_banking/config/config." .. file .. ".lua")
    end
    Config.Places = {
        { name = "atm", channel = "atm", points = vector3(0.0, 0.0, 0.0), models = { "prop_atm_01" } },
        { name = "bank", channel = "branch", label = "The bank", points = vector3(9.0, 0.0, 0.0), jobs = { police = 0 } },
    }
    if change then
        change(Config)
    end
    for _, file in ipairs({ "number", "limits", "move", "office", "wire", "envelope", "features", "rights", "book" }) do
        load_module("raven_banking/shared/domain/" .. file .. ".lua")
    end
    RavenPoints = {
        add = function(p) world.points[#world.points + 1] = p return p end, remove = function(p) world.gone[#world.gone + 1] = p end, clear = function() world.points = {} end,
        refreshBlips = function() end, active = function() return world.active end,
        input = function(_, _, _, fn) world.press = fn end,
    }
    load_module("raven_banking/config/functions/config.functions.client.lua")
    Config.Hooks.Notify = function(text, kind, code) world.notes[#world.notes + 1] = { text, kind, code } end
    Config.Hooks.PlaceName = function() return "Vespucci Boulevard" end
    Config.FrameworkLoaded = function() return true end
    Config.FrameworkJob = function(job) return job or { name = "none", grade = 0 } end
    for _, file in ipairs({ "window", "admin", "scan", "place", "main" }) do
        load_module("raven_banking/client/" .. file .. ".lua")
    end
    world.handlers.onClientResourceStart("raven_banking")
end

local MAIN <const>, OWN <const> = 1000482033, 1100332113

local function pack(balance)
    return { BankWire.accounts.pack({ number = MAIN, kind = 1, color = 1, balance = balance or 500, name = "" }), BankWire.accounts.pack({ number = OWN, kind = BankBook.new(Config).kind("personal").index, color = 3, balance = 70, name = "Boat" }) }
end

local function open()
    world.active = world.points[1]
    world.press(world.active)
    world.handlers["raven_banking:show"](1, 1, 1, pack(), 900)
end

local function last()
    return world.sent[#world.sent]
end

test("the key asks the server, and the page gets words for the numbers", function()
    boot()
    eq(#world.points, 2)
    open()
    eq({ world.sent[1][1], world.sent[1][2], world.sent[1][3] }, { "raven_banking:use", 1, 1 })
    local page = world.page[1]
    eq({ page.action, page.screen, page.title, page.cash }, { "open", "atm", "ATM", 900 })
    eq({ page.accounts[1].name, page.accounts[1].main, page.accounts[2].name, page.accounts[2].label }, { "Main account", true, "Boat", "Savings account" })
    eq(page.kinds, {}, "nothing can be opened at an ATM")
    eq(page.rules.open, false)
    eq(world.focus, true)
end)

test("a sign shows who gets the money, and is gone when signs are off", function()
    local function sign(config)
        config.Places[3] = { name = "garage", channel = "sign", label = "Garage", pays = "job:mechanic", amount = 250, points = vector3(5.0, 0.0, 0.0) }
    end
    boot(sign)
    eq(#world.points, 3)
    eq(world.points[3].text, Config.Locale.press_sign)
    world.active = world.points[3]
    world.handlers["raven_banking:show"](3, 1, BankBook.new(Config).channel("sign").index, pack(), 900, nil, { OWN, "Mechanic" })
    local page = world.page[1]
    eq({ page.screen, page.title, page.payee.number, page.payee.person, page.payee.amount, page.features.slip }, { "sign", "Garage", OWN, "Mechanic", 250, true })
    boot(function(config)
        sign(config)
        config.Features.signs = false
    end)
    eq(#world.points, 2)
end)

test("a player who walked on does not get the window", function()
    boot()
    world.active = nil
    world.handlers["raven_banking:show"](1, 1, 1, pack(), 900)
    eq(world.page, {})
    eq(last()[1], "raven_banking:leave")
end)

test("a request gets its own answer, once", function()
    boot()
    open()
    local first = world.nui.withdraw({ number = MAIN, amount = 100 })
    local ask = last()
    eq({ ask[1], ask[3], ask[4], ask[5] }, { "raven_banking:move", BankWire.DOES.withdraw, MAIN, 100 })
    local second = world.nui.people({})
    world.handlers["raven_banking:answer"](ask[2], true, 77, nil, 2500, 10)
    eq({ first.count, first.value.ok, first.value.text, first.value.fee }, { 1, true, "You took out $2,500", 10 })
    eq(second.count, nil)
    world.handlers["raven_banking:answer"](ask[2], true, 77, nil, 2500, 10)
    for _, fn in ipairs(world.late) do
        fn()
    end
    eq(first.count, 1)
    eq({ second.count, second.value.ok }, { 1, false }, "the server never answered")
end)

test("branches are on the map with their name", function()
    boot(function(config)
        config.Places[2].blip = { sprite = 108, color = 2 }
        config.Places[1].blip = { sprite = 1, name = "Cash", enable = false }
    end)
    for _, point in ipairs(world.points) do
        local blip = point.blip
        eq({ blip.enable, blip.name }, point.key == "bank" and { true, "The bank" } or { false, "Cash" })
    end
end)

test("amounts in texts have the sign of the config", function()
    boot(function(config)
        config.Currency = "%฿"
    end)
    world.handlers["raven_banking:notify"](RavenNotice.new(Config.Locale).pack("received", "success", 2500, "Omar B."))
    eq(world.notes[1][1], "%฿2,500 arrived from Omar B.")
end)

test("a no comes as a text", function()
    boot()
    open()
    local box = world.nui.withdraw({ number = MAIN, amount = 60000 })
    world.handlers["raven_banking:answer"](last()[2], false, RavenNotice.new(Config.Locale).pack("most", "error", 50000))
    eq(box.value.ok, false)
    assert(box.value.text:find("50,000", 1, true), box.value.text)
end)

test("what the page sends is made into numbers and texts first", function()
    boot()
    open()
    world.nui.transfer({ number = "x", amount = {}, to = "1.5", note = 5 })
    local ask = last()
    eq({ ask[4] == nil, ask[5] == nil, ask[6], ask[7] == nil }, { true, true, "", true })
    local count = #world.sent
    eq(world.nui.number({ number = "123" }).value.ok, false)
    eq(#world.sent, count, "a number that can not be one is not asked for")
end)

test("the history has places, streets and people", function()
    boot()
    open()
    local box = world.nui.history({ number = MAIN })
    local pack_row = BankWire.history.pack
    world.handlers["raven_banking:answer"](last()[2], true, {
        pack_row({ id = 170000000000001, kind = BankMove.KIND.withdraw, amount = -50, after = 10, channel = 1, place = 1, x = 5, y = 6, who = 0 }),
        pack_row({ id = 170000000000000, kind = BankMove.KIND.transfer, amount = 50, after = 60, channel = 2, place = 2, x = 0, y = 0, who = "Omar B.", other = OWN, person = "Omar B.", note = "rent" }),
        pack_row({ id = 169000000000000, kind = BankMove.KIND.script, amount = 5, channel = 0, place = 0, x = 0, y = 0 }),
    }, true, { 6, 55, 50 }, 7, 1798000000)
    local rows = box.value.rows
    eq({ rows[1].where, rows[1].who == nil, rows[1].at }, { "ATM, Vespucci Boulevard", true, 1700000000 })
    eq({ rows[2].where, rows[2].who, rows[2].other, rows[2].note }, { "The bank", "Omar B.", "110-0-33211-3", "rent" })
    eq({ rows[3].where, rows[3].who, rows[3].after }, {})
    eq({ box.value.more, box.value.days, box.value.count, box.value.today }, { true, { 6, 55, 50 }, 7, 1798000000 })
end)

test("closing answers everybody who waits and tells the server", function()
    boot()
    open()
    local box = world.nui.people({})
    world.nui.close({ idle = true })
    eq({ box.count, box.value.ok, world.focus }, { 1, false, false })
    eq(last()[1], "raven_banking:leave")
    eq(world.notes[1][3], "idle_closed")
    eq(world.nui.withdraw({ number = MAIN, amount = 1 }).value.ok, false)
end)

test("a script can keep it closed until it lets go or stops", function()
    boot()
    open()
    world.caller = "my_cuffs"
    world.out.block(true)
    eq(world.out.isOpen(), false)
    eq(world.press(world.points[1]), false)
    world.handlers.onResourceStop("my_cuffs")
    eq(world.press(world.points[1]), true)
end)

test("ATMs staff found show up once", function()
    boot()
    world.bag(nil, nil, { { 1, 4, 30.0, 0.0, 0.0 } })
    GlobalState.raven_banking = { { 1, 4, 30.0, 0.0, 0.0 }, { 1, 5, 60.0, 0.0, 0.0 }, { 77, 6, 0.0, 0.0, 0.0 } }
    world.bag(nil, nil, GlobalState.raven_banking)
    eq(#world.points, 4)
    world.handlers["esx:playerLoaded"]({ job = { name = "police", grade = 1 } })
    eq(#world.points, 4)
    eq(world.points[1].canSee(), true)
    world.handlers["esx:setJob"]({ name = "none", grade = 0 })
    local bank
    for _, point in ipairs(world.points) do
        bank = point.key == "bank" and point or bank
    end
    eq(bank.canSee(), false)
end)

test("an ATM staff placed brings its prop, and goes when they take it away", function()
    boot(function(config)
        config.Places[1].object = { model = "prop_bench" }
    end)
    world.bag(nil, nil, { { 1, 4, 30.0, 0.0, 5.0, 90.0, 1 }, { 1, 5, 60.0, 0.0, 0.0 } })
    eq(world.points[3].object, { model = "prop_atm_01", heading = 90.0, offset = -1.0 })
    eq(world.points[4].object, nil, "one of the map has its prop already")
    world.bag(nil, nil, { { 1, 5, 60.0, 0.0, 0.0 } })
    eq({ #world.gone, world.gone[1] == world.points[3] }, { 1, true })
    world.bag(nil, nil, { { 1, 5, 60.0, 0.0, 0.0 }, { 1, 9, 30.0, 0.0, 5.0, 10.0, 1 } })
    eq({ #world.points, world.points[5].object.heading }, { 5, 10.0 })
end)

test("the scan sends what stands around", function()
    boot()
    world.objects = { { model = "prop_atm_01", coords = vector3(5.0, 0.0, 1.0) }, { model = "prop_atm_01", coords = vector3(500.0, 0.0, 1.0) }, { model = "prop_bin", coords = vector3(1.0, 0.0, 1.0) } }
    world.handlers["raven_banking:scan"]()
    eq(last()[2], { 1, 5.0, 0.0, 2.0 })
end)

local function kindOf(name)
    return BankBook.new(Config).kind(name).index
end

local SHARED <const>, POLICE <const> = 1400000008, 2000000006

local function show(accounts, invites, place)
    world.active = world.points[place or 2]
    world.press(world.active)
    world.handlers["raven_banking:show"](place or 2, 1, 2, accounts, 900, invites)
    return world.page[#world.page]
end

local SURE <const> = { from = 50000, with = "hold", seconds = 1.2, own = false }

test("a goal and who may write come with the account, and go back as numbers", function()
    boot()
    local page = show({ BankWire.accounts.pack({ number = MAIN, kind = 1, color = 1, balance = 5, name = "", ask = "all", envelope = "none" }), BankWire.accounts.pack({ number = OWN, kind = 2, color = 3, balance = 5, name = "", goal = 900 }) })
    eq({ page.accounts[1].ask, page.accounts[1].envelope, page.accounts[1].goal == nil, page.accounts[2].goal, page.accounts[2].ask == nil }, { "all", "none", true, 900, true })
    world.nui.settings({ number = MAIN, color = 1, goal = 700, ask = "known", envelope = "all" })
    eq({ last()[3], last()[8], last()[9], last()[10] }, { BankWire.DOES.settings, 700, 2, 1 })
    world.nui.settings({ number = MAIN, color = 1, ask = "somebody" })
    eq({ last()[8] == nil, last()[9] == nil, last()[10] == nil }, { true, true, true })
end)

test("a large transfer tells the page what to do first, and carries the answer back", function()
    boot()
    open()
    local box = world.nui.transfer({ number = MAIN, amount = 60000, to = OWN, confirm = false })
    eq({ last()[3], last()[8] }, { BankWire.DOES.transfer, false })
    world.handlers["raven_banking:answer"](last()[2], false, RavenNotice.new(Config.Locale).pack("confirm", "error"))
    eq({ box.value.ok, box.value.ask }, { false, "hold" })
    for _, given in ipairs({ true, "1234" }) do
        world.nui.transfer({ number = MAIN, amount = 60000, to = OWN, confirm = given })
        eq(last()[8], given)
        world.nui.schedule({ number = MAIN, amount = 60000, to = OWN, every = 1, confirm = given })
        eq({ last()[8], last()[9] == nil, last()[10] }, { 1, true, given })
    end
    box = world.nui.transfer({ number = MAIN, amount = 60000, to = OWN })
    world.handlers["raven_banking:answer"](last()[2], false, RavenNotice.new(Config.Locale).pack("confirm_pin", "error"))
    eq(box.value.ask, "pin")
end)

test("pinned people have the nickname the player gave them", function()
    boot()
    open()
    local box = world.nui.people({})
    world.handlers["raven_banking:answer"](last()[2], true, {}, {}, { BankWire.people.pack({ number = OWN, person = "Omar B.", name = "Boss" }), BankWire.people.pack({ number = MAIN, person = "May K." }) })
    local pinned = box.value.pinned
    eq({ #pinned, pinned[1].name, pinned[1].nick, pinned[1].text, pinned[2].nick == nil }, { 2, "Omar B.", "Boss", "110-0-33211-3", true })
    world.nui.favorite({ to = OWN, name = "Boss" })
    eq({ last()[3], last()[4], last()[5] }, { BankWire.DOES.favorite, OWN, "Boss" })
    world.nui.favorite({ to = OWN, name = "" })
    eq(last()[5], "")
    world.nui.favorite({ to = OWN, name = false })
    eq(last()[5], false)
end)

local function receipts(count)
    local rows = {}
    for i = 1, count do
        rows[i] = BankWire.slips.pack({ id = 170000000000000 + i, number = MAIN, person = "Sara B.", kind = BankMove.KIND.transfer, amount = -500, fee = 5, place = 2, x = 1, y = 1, to = "Omar B.", other = OWN, note = "rent" })
    end
    return rows
end

test("receipts open on their own, and nothing of the bank answers behind them", function()
    boot()
    world.handlers["raven_banking:slips"](receipts(2))
    local page = world.page[1]
    eq({ page.screen, #page.slips, world.focus }, { "slip", 2, true })
    local slip = page.slips[1]
    eq({ slip.account.name, slip.account.text, slip.row.amount, slip.row.fee, slip.row.person, slip.row.other, slip.row.where, slip.row.note }, { "Sara B.", "100-0-48203-3", -500, 5, "Omar B.", "110-0-33211-3", "The bank", "rent" })
    local count = #world.sent
    eq(world.nui.withdraw({ number = MAIN, amount = 1 }).value.ok, false)
    eq(#world.sent, count)
    world.handlers["raven_banking:accounts"](pack(), 5)
    eq(#world.page, 1)
    world.nui.close({})
    eq(world.focus, false)
end)

test("receipts wait for nothing and never replace the window of the bank", function()
    boot()
    open()
    world.handlers["raven_banking:slips"](receipts(1))
    eq({ #world.page, world.page[1].screen }, { 1, "atm" })
end)

test("an account of somebody else has their name and only what the member may do", function()
    boot()
    local R = BankRights
    local page = show({
        pack()[1],
        BankWire.accounts.pack({ number = SHARED, kind = kindOf("shared"), color = 4, name = "", role = "member", rights = R.of({ "deposit", "withdraw" }), once = 500, day = 900, till = 1800000000, person = "Omar B." }),
        BankWire.accounts.pack({ number = POLICE, kind = kindOf("agency"), color = 6, balance = 10, name = "", role = "job", rights = R.of({ "see" }), person = "Police", why = "off_duty", frozen = "Tax" }),
    }, { BankWire.invites.pack({ number = SHARED, kind = kindOf("couple"), name = "", person = "Sara B.", rights = 127, till = 5 }) })
    local own, member, police = page.accounts[1], page.accounts[2], page.accounts[3]
    eq({ own.role, own.rights, own.many, own.invite }, { "owner", R.ALL, false, false })
    eq({ member.balance == nil, member.name, member.person, member.once, member.day }, { true, "Shared account", "Omar B.", 500, 900 })
    eq(member.can, { deposit = true, withdraw = true })
    eq({ member.many, member.equal, member.job, member.invite }, { true, false, false, false })
    eq({ police.name, police.job, police.frozen, police.why }, { "Police", true, "Tax", Config.Locale.off_duty })
    local invite = page.invites[1]
    eq({ #page.invites, invite.name, invite.person, invite.rights == nil }, { 1, "Couple account", "Sara B.", true }, "an account of two has no rights to read")
    eq(page.features, { number = true, playerId = true, notice = true, slip = true, pin = false, payAll = false, schedule = false, confirm = SURE, favorites = true, print = false })
    eq({ #page.rights.list, page.rights.out, page.rights.people, #page.rights.sets }, { #R.LIST, R.OUT, R.BIT.people, #Config.RightSets })
end)

test("the account of a gang has the name of the gang", function()
    boot()
    local R = BankRights
    local page = show({
        pack()[1],
        BankWire.accounts.pack({ number = SHARED, kind = kindOf("gang"), color = 4, balance = 70, name = "", role = "gang", rights = R.of({ "see", "deposit" }), day = 900, person = "Night Hawks" }),
        BankWire.accounts.pack({ number = POLICE, kind = kindOf("gang"), color = 4, name = "Reserve", role = "gang", rights = R.of({ "deposit" }), person = "Night Hawks" }),
    })
    local plain, named = page.accounts[2], page.accounts[3]
    eq({ plain.name, plain.label, plain.own, plain.person }, { "Night Hawks", "Night Hawks", "", "Night Hawks" })
    eq({ plain.role, plain.many, plain.job, plain.invite, plain.balance, plain.day }, { "gang", true, false, false, 70, 900 })
    eq(plain.can, { see = true, deposit = true })
    eq({ named.name, named.label, named.balance }, { "Reserve", "Night Hawks", nil })
    for _, kind in ipairs(page.kinds) do
        eq(kind.index ~= kindOf("gang"), true, "nobody opens one")
    end
end)

test("a feature that is off is off in the window", function()
    boot(function(config)
        config.Features.playerId = false
        config.Features.share = false
        config.Features.number = false
        config.Features.confirm = false
        config.Features.favorites = false
    end)
    local page = show(pack())
    eq(page.features, { number = false, playerId = false, notice = true, slip = true, pin = false, payAll = false, schedule = false, confirm = false, favorites = false, print = false })
    for _, kind in ipairs(page.kinds) do
        eq(kind.people, nil, "nothing with members can be opened")
    end
end)

test("members, grades and events come with names for the numbers", function()
    boot()
    show(pack())
    local box = world.nui.members({ number = SHARED })
    eq({ last()[1], last()[3], last()[4] }, { "raven_banking:read", BankWire.READS.members, SHARED })
    world.handlers["raven_banking:answer"](last()[2], true, {
        BankWire.members.pack({ uid = 1, person = "Sara B.", role = "owner", fixed = true, me = true, into = 5 }),
        BankWire.members.pack({ uid = 2, person = "Omar B.", role = "invited", rights = 4 }),
    }, { BankWire.grades.pack({ grade = 0, name = "Recruit", rights = 4 }) }, 95)
    eq({ #box.value.rows, box.value.rows[1].role, box.value.rows[1].me, box.value.rows[2].role }, { 2, "owner", true, "invited" })
    eq({ box.value.grades[1].name, box.value.give }, { "Recruit", 95 })

    box = world.nui.log({ number = SHARED })
    world.handlers["raven_banking:answer"](last()[2], true, {
        BankWire.log.pack({ id = 170000000000002, kind = BankMove.DEED.invited, who = 0, person = "Omar B.", rights = 4 }),
        BankWire.log.pack({ id = 170000000000001, kind = BankMove.DEED.frozen, rights = 0, text = "Tax" }),
        BankWire.log.pack({ id = 170000000000000, kind = BankMove.DEED.removed, who = "Omar B.", person = 0, rights = 0 }),
    })
    local rows = box.value.rows
    eq({ rows[1].kind, rows[1].who, rows[1].person, rows[1].rights, rows[1].at }, { "invited", "You", "Omar B.", 4, 1700000000 })
    eq({ rows[2].label, rows[2].who == nil, rows[2].rights == nil, rows[2].text }, { Config.Locale.log.frozen, true, true, "Tax" })
    eq({ rows[3].who, rows[3].person }, { "Omar B.", "You" })
end)

test("what the page sends about members", function()
    boot()
    show(pack())
    local function asked()
        local ask = last()
        return { table.unpack(ask, 3, ask.n) }
    end
    local DOES = BankWire.DOES
    world.nui.invite({ number = SHARED, to = OWN, rights = 12, once = 5, day = 6, days = 7 })
    eq(asked(), { DOES.invite, SHARED, tostring(OWN), 12, 5, 6, 7 })
    world.nui.answer({ number = SHARED, yes = "true" })
    eq(asked(), { DOES.answer, SHARED, false }, "only a real yes is one")
    world.nui.member({ number = SHARED, uid = 3, rights = {}, once = 1.5, day = "x" })
    local ask = last()
    eq({ ask[3], ask[5], ask[6] == nil, ask[7] == nil, ask[8] == nil, ask[9] == nil }, { DOES.member, 3, true, true, true, true })
    world.nui.grade({ number = POLICE, grade = 2, rights = 0, once = 0, day = 0 })
    eq(asked(), { DOES.grade, POLICE, 2, 0, 0, 0 })
    for _, name in ipairs({ "remove", "owner" }) do
        world.nui[name]({ number = SHARED, uid = 3 })
        eq(asked(), { DOES[name], SHARED, 3 })
    end
    for _, name in ipairs({ "leave", "keep" }) do
        world.nui[name]({ number = SHARED })
        eq(asked(), { DOES[name], SHARED })
    end
    world.nui.player({ id = "12" })
    eq(asked(), { BankWire.READS.player, 12 })
end)

test("what was done has its own text, also when somebody has to agree first", function()
    boot()
    show(pack())
    local L <const> = Config.Locale
    local function text(name, data, second)
        local box = world.nui[name](data)
        world.handlers["raven_banking:answer"](last()[2], true, SHARED, second)
        return box.value.text
    end
    eq({ text("invite", { number = SHARED }, true), text("invite", { number = SHARED }) }, { L.invited, L.added })
    eq({ text("answer", { number = SHARED, yes = true }, true), text("answer", { number = SHARED }) }, { L.joined, L.declined })
    eq({ text("closeAccount", { number = SHARED }, true), text("closeAccount", { number = SHARED }) }, { L.close_sent, L.closed_account })
    eq({ text("remove", { number = SHARED }), text("leave", { number = SHARED }), text("owner", { number = SHARED }) }, { L.removed, L.left, L.owner_given })
    eq({ text("keep", { number = SHARED }), text("grade", { number = SHARED }), text("member", { number = SHARED }) }, { L.kept, L.member_saved, L.member_saved })
end)

local function staffed(config)
    config.Features.admin = true
end

test("the window of staff gets its own answers, and the bank ones are quiet meanwhile", function()
    boot(staffed)
    world.handlers["raven_banking:admin"]()
    local page = world.page[#world.page]
    eq({ page.action, page.screen, page.title, page.features, world.focus }, { "open", "admin", Config.Locale.ui.admin, { holds = true, freeze = true, slip = false, pin = false }, true })

    local count = #world.sent
    eq(world.nui.deposit({ number = MAIN, amount = 5 }).value, { ok = false })
    eq(#world.sent, count)
    world.handlers["raven_banking:accounts"](pack(700), 50)
    eq(world.page[#world.page], page, "a change of their own accounts does not reach it")

    local box = world.nui.adminFind({ text = "sara" })
    eq({ last()[1], last()[3], last()[4] }, { "raven_banking:adminAsk", BankWire.ADMINS.find, "sara" })
    world.handlers["raven_banking:answer"](last()[2], true, {
        BankWire.found.pack({ number = MAIN, kind = 1, color = 1, balance = 5, person = "Sara Berg", owner = "sara", id = 4, frozen = "Tax", since = 9 }),
        BankWire.found.pack({ number = OWN, kind = BankBook.new(Config).kindOfJob("police").index, color = 1, balance = 5, owner = "job:police" }),
        BankWire.found.pack({ number = SHARED, kind = kindOf("gang"), color = 1, balance = 5, owner = "gang:12", person = "Night Hawks" }),
    }, true)
    local rows = box.value.rows
    eq({ rows[1].text, rows[1].label, rows[1].person, rows[1].job, rows[1].frozen, box.value.more }, { BankNumber.show(MAIN, Config.NumberFormat), "Main account", "Sara Berg", nil, "Tax", true })
    eq({ rows[2].job, rows[2].person }, { "police", BankBook.new(Config).kindOfJob("police").jobs.police.label })
    eq({ rows[1].gang, rows[2].gang, rows[3].gang, rows[3].job, rows[3].person }, { nil, nil, true, nil, "Night Hawks" })

    box = world.nui.adminLook({ number = MAIN })
    world.handlers["raven_banking:answer"](last()[2], true, BankWire.found.pack({ number = MAIN, kind = 1, color = 1, owner = "sara" }),
        { BankWire.members.pack({ uid = 1, person = "Sara Berg", role = "owner", fixed = true }) }, {},
        { BankWire.log.pack({ id = 170000000000001, kind = BankMove.DEED.frozen, who = "Kim Berg", rights = 0, text = "Tax" }) },
        { BankWire.history.pack({ id = 170000000000001, kind = 1, amount = 5, after = 9, channel = 0, place = 0, x = 0, y = 0 }) }, false, { 0, 5, 0 }, 30, 1000)
    eq({ box.value.account.number, box.value.account.balance, box.value.people[1].person, box.value.log[1].who, box.value.rows[1].amount, box.value.count }, { MAIN, nil, "Sara Berg", "Kim Berg", 5, 30 })

    world.nui.adminHistory({ number = MAIN, before = "17" })
    eq({ last()[3], last()[4], last()[5] }, { BankWire.ADMINS.history, MAIN, 17 })
    box = world.nui.adminFreeze({ number = MAIN, reason = "Tax" })
    eq({ last()[3], last()[4], last()[5] }, { BankWire.ADMINS.freeze, MAIN, "Tax" })
    world.handlers["raven_banking:answer"](last()[2], false, "freeze_why", "error")
    eq(box.value.ok, false)
    box = world.nui.adminFreeze({ number = MAIN, reason = "Tax" })
    world.handlers["raven_banking:answer"](last()[2], true)
    eq(box.value, { ok = true }, "done, and the server could not read it again")
    box = world.nui.adminLook({ number = MAIN })
    world.late[#world.late]()
    eq(box.value, { ok = false, text = Config.Locale.staff_database }, "no answer, and no word about a balance of their own")
    world.nui.close({})
    eq({ last()[1], world.focus }, { "raven_banking:leave", false })
end)

test("the window of staff stays closed while a script keeps it closed or the feature is off", function()
    boot(staffed)
    eq(world.nui.adminFind({ text = "sara" }).value, { ok = false })
    open()
    eq(world.nui.adminFind({ text = "sara" }).value, { ok = false }, "the window of a player has no answers for it")
    boot(staffed)
    world.caller = "my_cuffs"
    world.out.block(true)
    world.handlers["raven_banking:admin"]()
    eq({ #world.page, last()[1] }, { 0, "raven_banking:leave" })
    boot(function(config)
        config.Features.admin = false
    end)
    world.handlers["raven_banking:admin"]()
    eq(#world.page, 0)
end)

test("walking away from an ATM closes the bank, not the window of staff", function()
    boot(staffed)
    open()
    world.points[1].onExit(world.points[1])
    eq(world.out.isOpen(), false)
    world.handlers["raven_banking:admin"]()
    world.points[1].onExit(world.points[1])
    eq(world.out.isOpen(), true)
end)

test("a change while the window is open brings the invitations and the kinds along", function()
    boot()
    show(pack())
    world.handlers["raven_banking:accounts"](pack(700), 50, { BankWire.invites.pack({ number = SHARED, kind = kindOf("shared"), name = "Trip", person = "Omar B.", rights = 3 }) })
    local page = world.page[#world.page]
    eq({ page.action, page.cash, page.accounts[1].balance, page.invites[1].name, page.invites[1].rights }, { "accounts", 50, 700, "Trip", 3 })
    assert(#page.kinds > 0)
end)
