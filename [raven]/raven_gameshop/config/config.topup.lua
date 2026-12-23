Config.Packages = {}
Config.Promotions = {}

function AddPackage(def)
    Config.Packages[#Config.Packages + 1] = def
end

function AddPromotion(def)
    Config.Promotions[#Config.Promotions + 1] = def
end

--@ TOP UP
--@ Read this before you turn it on. The rules of the platform forbid selling in-game currency for real money, forbid boxes with a random
--@ prize that are paid with real money or with bought currency, and allow Tebex as the only payment provider. A server that breaks
--@ them can lose its key. The top up is off until you decide, everything else works without it
Config.Topup = {
    enable = false,

    --@ What the money becomes, a name of Config.Customs with saved = true
    custom = "donate",

    --@ Points for 1 of your money when a player types an amount of their own
    rate = 1,

    --@ Shown next to every price
    symbol = "฿",

    --@ An amount of their own next to the packages, false sells only packages. quick are buttons with an amount
    own = { least = 20, most = 5000, quick = { 50, 100, 300, 500, 1000 } },

    --@ Minutes a player has to send the money. After that the order stays for some days, so a slip from that time can still be handed in
    minutes = 30,
    days = 2,

    --@ A slip with another amount than the order: "points" gives points for what was really sent, "review" lets the staff decide
    mismatch = "points",

    --@ How many slips and gift links a player can hand in: 8 in 30 minutes. Every one of them can cost you money at the slip service
    checks = { count = 8, minutes = 30 },

    --@ How many orders a player can start: 10 in 60 minutes
    orders = { count = 10, minutes = 60 },

    --@ Seconds the clock of a bank may be wrong
    slack = 600,

    --@ Orders of one player that wait for the staff, no new one starts after that
    reviews = 3,

    --@ The ways to send money. enable = false hides one. Keys of slip services do NOT belong here, players can read this file. They are
    --@ in config/functions/config.payment.server.lua
    --@ kind      "promptpay"  a QR code with the amount in it. account is a phone number, a tax number or an e-wallet number
    --@           "bank"       an account to send to. bank and account are shown, image is a QR picture of your own if you have one
    --@           "wallet"     a TrueMoney number to send to, needs a slip service that knows the number
    --@           "voucher"    a TrueMoney gift link, the money goes to the number in config.payment.server.lua
    --@           "link"       a page of yours like a web shop. It has to tell the server itself, see the README
    --@ holder    the name of the owner as players see it
    --@ names     parts of the name as a slip shows it, one for each language. A slip for somebody else is refused with them
    --@ bonus     percent on top for this way
    --@ least, most, open, label, description, icon
    channels = {
        { name = "promptpay", kind = "promptpay", label = "PromptPay QR", icon = "qr", account = "0800000000", holder = "Your Name", names = { "Your", "Name" }, enable = false },
        { name = "bank", kind = "bank", label = "Bank transfer", icon = "bank", bank = "Your bank", account = "000-0-00000-0", holder = "Your Name", names = { "Your", "Name" }, enable = false },
        { name = "wallet", kind = "wallet", label = "TrueMoney Wallet", icon = "wallet", account = "0800000000", holder = "Your Name", enable = false },
        { name = "voucher", kind = "voucher", label = "TrueMoney gift link", icon = "gift", enable = false },
        { name = "web", kind = "link", label = "Web shop", icon = "globe", url = "https://example.tebex.io", enable = true },
    },
}

--@ PACKAGE
--@ name         the id, unique
--@ label        what players read
--@ price        in your money: 99 or 99.50
--@ points       how many of Config.Topup.custom
--@ first        points on top the first time a player buys it
--@ gives        what comes with it, like the prizes of a set but without a chance: { { item = "bread", count = 5 }, { box = "surprise_box", count = 3 } }
--@ limit        { count = 1, ever = true }, { count = 2, every = "week" }, with per = "server" for everybody together
--@ open         when it is there: { after = "2026-12-24", before = "2027-01-02" }
--@ tag          a short word on the card, like "Popular"
--@ require, description, image, color

AddPackage({ name = "points_100", label = "Handful of points", price = 100, points = 100, first = 100 })
AddPackage({ name = "points_300", label = "Bag of points", price = 300, points = 330 })
AddPackage({ name = "points_500", label = "Case of points", price = 500, points = 575, tag = "Popular" })
AddPackage({ name = "points_1000", label = "Vault of points", price = 1000, points = 1200, tag = "Best value" })

AddPackage({
    name = "starter_pack",
    label = "Starter pack",
    description = "Once for every player",
    price = 59,
    points = 50,
    gives = { { box = "surprise_box", count = 3 }, { account = "money", count = 10000 } },
    limit = { count = 1, ever = true },
})

AddPackage({
    name = "holiday_pack",
    label = "Holiday pack",
    description = "Only during the holidays",
    price = 199,
    points = 220,
    gives = { { box = "surprise_box", count = 10 } },
    limit = { count = 2, every = "week" },
    open = { after = "2026-12-20", before = "2027-01-04" },
    color = "#ffb340",
})

--@ PROMOTION
--@ A banner on the first page, and what it changes while it is there. With two at once the higher bonus and the higher discount count
--@ name, label, description, image, color
--@ open         when it is there. Without it always
--@ bonus        percent more points
--@ off          percent off the price of packages
--@ packages     only for these packages, left out for all of them and for an amount of their own
--@ gives        comes on top of every top up it is for, also of the smallest amount of their own. Nothing of it when less arrives than was ordered
--@ go           where the banner leads: "topup", the name of a section or of a set

AddPromotion({
    name = "holidays",
    label = "Holiday bonus",
    description = "20 percent more points on every top up",
    bonus = 20,
    open = { after = "2026-12-20", before = "2027-01-04" },
    go = "topup",
    color = "#ffb340",
})

AddPromotion({
    name = "night_sale",
    label = "Black market",
    description = "New offers every week, turn a card to see yours",
    go = "black_market",
})
