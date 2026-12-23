load_module("raven_lib/shared/domain/things.lua")
load_module("raven_lib/shared/domain/limits.lua")
load_module("raven_gameshop/shared/domain/book.lua")
load_module("raven_gameshop/shared/domain/shelf.lua")
load_module("raven_gameshop/shared/domain/draw.lua")
load_module("raven_gameshop/shared/domain/topup.lua")

local Topup = GameshopTopup
local QR = { name = "qr", kind = "promptpay", account = "081-234-5678", names = { "Somchai", "สมชาย" } }

local function read(more)
    local problems = {}
    local config = { Customs = { donate = { label = "Donate", saved = true } }, Topup = { enable = true, channels = { QR }, own = { least = 20, most = 5000, quick = { 1, 50 } } }, Packages = {}, Promotions = {} }
    for key, value in pairs(more or {}) do
        config[key] = value
    end
    local book = GameshopBook.new(config)
    for i, text in ipairs(book.problems) do
        problems[i] = text
    end
    return book.topup, problems, book
end

test("the_code_of_promptpay_is_the_one_banks_read", function()
    eq(("%04X"):format(Topup.crc("123456789")), "29B1")
    eq(Topup.promptpay("0801234567"), "00020101021129370016A000000677010111011300668012345675802TH530376463046197")
    eq(Topup.promptpay("081-234-5678", 9950):find("540599.50", 1, true) ~= nil, true)
    eq({ Topup.promptpay("12345", 100), (Topup.target("1-2345-67890-12-3")), (Topup.target("123456789012345")) }, { nil, "02", "03" })
end)

test("money_is_counted_without_rounding", function()
    eq({ Topup.money(99), Topup.money("99.50"), Topup.money(0.29), Topup.money(1.005), Topup.money(0), Topup.money(-5), Topup.money(0 / 0), Topup.money(math.huge) }, { 9900, 9950, 29, nil, nil, nil, nil, nil })
end)

test("a_package_with_everything_that_is_open", function()
    local topup, problems = read({
        Packages = { { name = "p100", price = 100, points = 100, first = 100 }, { name = "car", price = 299, gives = { { vehicle = "sultan" } } } },
        Promotions = {
            { name = "xmas", bonus = 50, open = { after = "2026-12-24", before = "2026-12-26" } }, { name = "small", bonus = 10 },
            { name = "sale", off = 20, packages = "car", gives = { { item = "bread" } } }, { name = "news", go = "topup" },
        },
    })
    eq(problems, {})
    local during, after = os.time({ year = 2026, month = 12, day = 25, hour = 12 }), os.time({ year = 2026, month = 12, day = 28, hour = 12 })
    local function quote(...)
        local out = Topup.quote(topup, ...)
        return { out.amount, out.points, out.bonus, #out.things, #out.promos }
    end
    eq(quote(topup.package.p100, nil, nil, during, true), { 10000, 100, 150, 0, 2 })
    eq(quote(topup.package.p100, nil, { bonus = 5 }, after), { 10000, 100, 15, 0, 1 })
    eq(quote(topup.package.car, nil, nil, after), { 23920, 0, 0, 2, 2 })
    eq(quote(nil, 5050, nil, after), { 5050, 50, 5, 0, 1 })
end)

test("a_mistake_turns_a_package_or_a_channel_off", function()
    for _, row in ipairs({
        { { name = "a", price = 0, points = 1 }, "price has to be" }, { { name = "a", price = 5 }, "gives nothing" }, { { name = "a", price = 5, points = 1.5 }, "whole numbers" },
        { { name = "a", price = 5, gives = { { item = "x", count = { 1, 5 } } } }, "one count" }, { { name = "a", price = 5, gives = { { list = "x" } } }, "" },
        { { name = "a", price = 5, points = 1, limit = { count = 0 } }, "limit has to look like" },
    }) do
        local topup, problems = read({ Packages = { row[1] } })
        eq({ row[2], #topup.packages, table.concat(problems, " "):find(row[2], 1, true) ~= nil }, { row[2], 0, true })
    end
    for _, row in ipairs({
        { { name = "a", kind = "bank", account = "123-4-56789-0" }, "names has to be" }, { { name = "a", kind = "promptpay", account = "12", names = "x" }, "account has to be" },
        { { name = "a", kind = "link", url = "http://x.com" }, "https" }, { { name = "a", kind = "cash" }, "kind has to be" },
    }) do
        local topup, problems = read({ Topup = { enable = true, channels = { row[1] } } })
        eq({ row[2], topup.enable, table.concat(problems, " "):find(row[2], 1, true) ~= nil }, { row[2], false, true })
    end
    local topup, problems = read({ Topup = { enable = true, channels = { QR, { name = "off", kind = "bank", enable = false } }, custom = "ghost" } })
    eq({ topup.enable, #topup.channels, #problems }, { false, 1, 1 })
end)

local SLIP <const> = "0041000600000101030140220014242082547BPM049885102TH91049C30"

test("the_number_of_a_transfer_comes_out_of_the_code", function()
    eq({ Topup.reference(SLIP) }, { "014242082547BPM04988", "014" })
    eq({ Topup.reference("hello"), Topup.reference("00"), Topup.reference("0004abcd"), Topup.reference("") }, { nil, nil, nil, nil })
end)

test("only_what_could_be_a_slip_is_asked_about", function()
    eq({ Topup.proof(1, " " .. SLIP .. " "), Topup.proof(1, "short"), Topup.proof(1, ("x"):rep(300)), Topup.proof(1, 5), Topup.proof(1, ("a\n"):rep(20)) }, { SLIP, nil, nil, nil, nil })
    eq({ Topup.proof(2, "https://cdn.example.com/a/slip.jpg?x=1"), Topup.proof(2, "http://a.com/x"), Topup.proof(2, "https://a.com/x y"), Topup.proof(2, "file:///c"), Topup.proof(2, "https://localhost/x") },
        { "https://cdn.example.com/a/slip.jpg?x=1", nil, nil, nil, nil })
    eq({ Topup.proof(3, "https://gift.truemoney.com/campaign/?v=AbC123def456"), Topup.proof(3, "https://evil.com/campaign/?v=AbC123def456"), Topup.proof(3, "AbC123def456"), Topup.proof(3, "a/../b") },
        { "AbC123def456", nil, "AbC123def456", nil })
    eq(Topup.proof(4, SLIP), nil)
end)

test("a_hidden_account_number_has_to_fit", function()
    eq({ Topup.sameAccount("xxx-x-x3109-x", "123-4-53109-7"), Topup.sameAccount("xxx-x-x3109-x", "123-4-53108-7"), Topup.sameAccount("***-***-5678", "0812345678"), Topup.sameAccount("xxx-xxx-xx78", "0812345678"),
        Topup.sameAccount(nil, "0812345678"), Topup.sameAccount("", "0812345678"), Topup.sameAccount("+66-8x-xxx-5678", "0812345678") }, { true, false, true, false, false, false, true })
end)

test("the_time_of_a_slip", function()
    eq({ Topup.timeOf("1970-01-01T00:00:00Z"), Topup.timeOf("2024-01-15T14:30:00+07:00"), Topup.timeOf("2024-01-15T07:30:00.000Z"), Topup.timeOf("2024-01-15T14:30:00"), Topup.timeOf("2024-02-29 23:59:59Z"), Topup.timeOf("soon") },
        { 0, 1705303800, 1705303800, 1705303800, 1709251199, nil })
end)

test("a_long_text_is_refused_before_it_is_read", function()
    eq({ Topup.proof(1, "x" .. (" "):rep(200000) .. "x"), Topup.proof(2, "https://a.com/" .. ("a"):rep(600)) }, {})
end)

test("a_slip_only_pays_when_everything_is_right", function()
    local topup = read()
    local order = { created = 100000, amount = 9900 }
    local function judge(more, channel)
        local slip = { ref = "a", amount = 9900, time = 100100, account = "xxx-xxx-5678", names = { "MR. SOMCHAI J." } }
        for key, value in pairs(more or {}) do
            slip[key] = value ~= "nil" and value or nil
        end
        return { Topup.judge(topup, order, channel or topup.channels[1], slip, 600) }
    end
    eq({ judge(), judge({ amount = 5000 }) }, { { nil, false }, { nil, true } })
    eq({ judge({ account = "xxx-xxx-5679" }), judge({ names = { "MR. SOMSAK" } }), judge({ names = {} }), judge({ account = "nil", proxy = "xxx-xxx-5678" }) }, { { "slip_other" }, { "slip_other" }, { "slip_other" }, { nil, false } })
    eq({ judge({ time = 99000 }), judge({ time = 100000 + 3600 + 601 }), judge({ time = "nil" }) }, { { "slip_time" }, { "slip_time" }, { "slip_bad" } })
    eq({ judge({ ref = "nil" }), judge({ amount = 0 }), judge({ amount = "nil" }) }, { { "slip_bad" }, { "slip_bad" }, { "slip_bad" } })
    --@ A wallet slip has no name, so whoever checks it has to know the account
    local wallet = { kind = "wallet", account = "0812345678", names = {} }
    eq({ judge(nil, wallet), judge({ matched = true, account = "nil" }, wallet) }, { { "slip_other" }, { nil, false } })
end)
