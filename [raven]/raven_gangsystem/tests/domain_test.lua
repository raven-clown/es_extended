load_module("raven_gangsystem/shared/domain/text.lua")
load_module("raven_gangsystem/shared/domain/goods.lua")
load_module("raven_gangsystem/shared/domain/welfare.lua")
load_module("raven_gangsystem/shared/domain/ranking.lua")
load_module("raven_gangsystem/shared/domain/fields.lua")
load_module("raven_gangsystem/shared/domain/kinds.lua")
load_module("raven_gangsystem/shared/domain/book.lua")
load_module("raven_gangsystem/shared/domain/rules.lua")
load_module("raven_gangsystem/shared/domain/council.lua")
load_module("raven_gangsystem/shared/domain/deeds.lua")

local Text, Kinds, Book, Rules, Council, Deeds = GangText, GangKinds, GangBook, GangRules, GangCouncil, GangDeeds

local function config(change)
    Config = nil
    load_module("raven_gangsystem/config/config.general.lua")
    load_module("raven_gangsystem/config/config.fields.lua")
    load_module("raven_gangsystem/config/config.shop.lua")
    load_module("raven_gangsystem/config/config.welfare.lua")
    load_module("raven_gangsystem/config/config.ranking.lua")
    load_module("raven_gangsystem/config/config.types.lua")
    for _, name in ipairs({ "gang", "family", "mc", "lady" }) do
        load_module("raven_gangsystem/config/types/" .. name .. ".lua")
    end
    if change then change(Config) end
    return Kinds.build(Config)
end

local function yes() return true end

local function world(kinds)
    local book = Book.new(Text.same)
    local gang = book:addGang({ id = 1, type = "gang", name = "Hawks", tag = "HWK", tier = "A" })
    local id = 0
    local function add(rank, reserve)
        id = id + 1
        return book:addMember({ id = id, identifier = "char" .. id, gang = 1, rank = rank, reserve = reserve or false, joined = id, type = "gang" })
    end
    return book, gang, add
end

test("a name is one clean line, letters of any language count as one", function()
    eq(Text.clean("  The \n  Hawks ", 2, 24), "The Hawks")
    eq(Text.clean("\u{E40}\u{E2B}\u{E22}\u{E35}\u{E48}\u{E22}\u{E27}", 2, 24), "\u{E40}\u{E2B}\u{E22}\u{E35}\u{E48}\u{E22}\u{E27}")
    eq(Text.clean("~r~Red^1", 2, 24), "rRed1")
    eq(Text.clean("a\u{202E}b", 2, 24), "ab")
    eq(Text.clean("a", 2, 24), nil)
    eq(Text.clean(("x"):rep(25), 2, 24), nil)
    eq(Text.clean(12, 2, 24), nil)
    eq(Text.clean("\255\254", 1, 24), nil)
    eq(Text.same("The Hawks"), Text.same("the  hawks"))
    eq({ Text.clean("Haw\u{AD}ks\u{2066}", 2, 24), Text.clean("\u{3164}\u{3164}", 2, 24), Text.clean("\u{200D}\u{200D}", 2, 24) }, { "Hawks", nil, nil })
    eq(Text.clean("The\u{A0}Hawks", 2, 24), "The Hawks")
    eq(Text.same("\u{41C}\u{418}\u{420}"), Text.same("\u{43C}\u{438}\u{440}"))
    eq(Text.same("\u{C9}toile"), Text.same("\u{E9}toile"))
end)

test("a tag has only letters the map can show", function()
    eq(Text.tag("hwk", 2, 4), "HWK")
    eq(Text.tag("H K", 2, 4), nil)
    eq(Text.tag("\u{E01}\u{E02}", 2, 6), nil)
    eq(Text.tag("HAWKS", 2, 4), nil)
end)

test("a logo comes over https from a host of the list", function()
    local hosts = { "i.imgur.com" }
    eq(Text.link("https://i.imgur.com/a.png", hosts), "https://i.imgur.com/a.png")
    for link, why in pairs({
        ["http://i.imgur.com/a.png"] = "bad_link",
        ["https://i.imgur.com"] = "bad_link",
        ["https://i.imgur.com:444/a.png"] = "bad_link",
        ["https://i.imgur.com@evil.com/a.png"] = "bad_link",
        ["https://evil.com/i.imgur.com/a.png"] = "bad_host",
        ["https://x.i.imgur.com/a.png"] = "bad_host",
        ["https://i.imgur.com/a.png')"] = "bad_link",
        ["javascript:alert(1)"] = "bad_link",
    }) do
        eq({ Text.link(link, hosts) }, { nil, why }, link)
    end
    eq({ Text.link("https://i.imgur.com/a.png", {}) }, { nil, "bad_host" })
end)

test("the config as it is has no problem", function()
    local kinds, problems = config()
    eq(problems, {})
    eq(#kinds.list, 4)
    eq(kinds.of.lady.require, { sex = "f" })
    eq(kinds.of.mc.tiers[1].name, "S")
end)

test("wrong values are told and never give more", function()
    local kinds, problems = config(function(c)
        c.Features.kick = "yes"
        c.Features.logoLink = true
        c.Defaults.tiers[1].members = "20"
        c.Defaults.reserve = { "seen", "fly" }
        c.Types[4].def.require = "f"
        c.Types[2].def.features = { nothing = false, history = "no" }
    end)
    eq(kinds.features.kick, false)
    eq(kinds.features.logoLink, false)
    eq(kinds.of.gang.tiers[1].members, 1)
    eq(kinds.of.gang.reserve, { seen = true })
    eq(kinds.of.lady.closed, true)
    eq(kinds.of.family.features, { history = false })
    local said = table.concat(problems, "\n")
    for _, part in ipairs({ "Features.kick", "logoLink", "members", "fly", "require", "nothing" }) do
        eq(said:find(part, 1, true) ~= nil, true, part)
    end
end)

test("without the window its pages are off without a complaint", function()
    local kinds, problems = config(function(c) c.Features.window = false end)
    eq({ kinds.features.board, kinds.features.council }, { false, false })
    eq(problems, {})
end)

test("a right goes with its switch for the server, a type, a tier and another resource", function()
    local kinds = config(function(c)
        c.Defaults.tiers[5].features = { invite = false }
        c.Types[2].def.features = { kick = false }
        c.Rights[#c.Rights + 1] = { group = "shop", name = "till", resource = "my_shop" }
    end)
    local gang, family = kinds.of.gang, kinds.of.family
    eq(Kinds.has(kinds, "invite", gang, gang.tiers[1], yes), true)
    eq(Kinds.has(kinds, "invite", gang, gang.tiers[5], yes), false)
    eq(Kinds.has(kinds, "kick", family, family.tiers[1], yes), false)
    eq(Kinds.has(kinds, "till", gang, gang.tiers[1], yes), true)
    eq(Kinds.has(kinds, "till", gang, gang.tiers[1], function() return false end), false)
    eq(Kinds.has(kinds, "fly", gang, gang.tiers[1], yes), false)
end)

local MONEY <const> = { "bank_see", "bank_in", "bank_out", "bank_manage" }

local function money(kinds, set, kind, running)
    local out = {}
    for _, name in ipairs(MONEY) do
        out[#out + 1] = set[name] and Kinds.has(kinds, name, kind, kind.tiers[1], running) and name:sub(6) or nil
    end
    return table.concat(out, " ")
end

test("the rights for the account of the gang go to the ranks as agreed", function()
    local kinds = config()
    local got = {}
    for _, kind in ipairs(kinds.list) do
        for _, rank in ipairs(kind.ranks) do
            got[kind.name .. " " .. rank.name] = money(kinds, rank.rights, kind, yes)
        end
        got[kind.name .. " reserve"] = money(kinds, kind.reserve, kind, yes)
    end
    eq(got, {
        ["gang leader"] = "see in out manage", ["gang deputy"] = "see in out", ["gang member"] = "see in", ["gang reserve"] = "",
        ["family leader"] = "see in out manage", ["family elder"] = "see in out", ["family member"] = "see in", ["family reserve"] = "",
        ["mc leader"] = "see in out manage", ["mc deputy"] = "see in out", ["mc sergeant"] = "see in", ["mc member"] = "see in", ["mc prospect"] = "", ["mc reserve"] = "",
        ["lady leader"] = "see in out manage", ["lady deputy"] = "see in out", ["lady member"] = "see in", ["lady reserve"] = "",
    })
end)

test("nobody has a right for the account without the bank or with the switch off", function()
    local function leader(change, running)
        local kinds = config(change)
        local kind = kinds.of.gang
        return money(kinds, kind.ranks[1].rights, kind, running)
    end
    eq(leader(nil, yes), "see in out manage")
    eq(leader(nil, function(name) return name ~= "raven_banking" end), "")
    eq(leader(function(c) c.Features.bank = false end, yes), "")
    eq(leader(function(c) c.Types[1].def.features = { bank = false } end, yes), "")
    eq(leader(function(c) c.Defaults.tiers[1].features = { bank = false } end, yes), "")
end)

test("paying bills is a right apart from taking money out, for the leader and who comes after them", function()
    local kinds = config()
    local got = {}
    for _, kind in ipairs(kinds.list) do
        for _, rank in ipairs(kind.ranks) do
            if rank.rights.bank_bill then got[#got + 1] = kind.name .. " " .. rank.name end
        end
        eq(kind.reserve.bank_bill, nil)
    end
    eq(got, { "gang leader", "gang deputy", "family leader", "family elder", "mc leader", "mc deputy", "lady leader", "lady deputy" })
end)

test("nobody pays bills for the gang without the bank, the bills or their switches", function()
    local function can(change, missing)
        local kinds = config(change)
        local kind = kinds.of.gang
        return Kinds.has(kinds, "bank_bill", kind, kind.tiers[1], function(name) return name ~= missing end)
    end
    eq({ can(), can(nil, "raven_banking"), can(nil, "raven_billing") }, { true, false, false })
    eq({ can(function(c) c.Features.bankBills = false end), can(function(c) c.Features.bank = false end) }, { false, false })
    for _, name in ipairs({ "bank", "bankBills" }) do
        eq(can(function(c) c.Types[1].def.features = { [name] = false } end), false, name)
        eq(can(function(c) c.Defaults.tiers[1].features = { [name] = false } end), false, name)
    end
end)

test("rights for vehicles go with the vehicles of a type and a tier", function()
    local function can(change)
        local kinds = config(change)
        local kind, out = kinds.of.gang, {}
        for _, name in ipairs({ "car_take", "car_rules", "car_lock" }) do out[#out + 1] = Kinds.has(kinds, name, kind, kind.tiers[1], yes) end
        return out
    end
    eq(can(), { true, true, true })
    eq(can(function(c) c.Types[1].def.features = { cars = false } end), { false, false, false })
    eq(can(function(c) c.Defaults.tiers[1].features = { cars = false } end), { false, false, false })
end)

test("a right that names its resources wrong is left out", function()
    for _, wrong in ipairs({ 5, false, {}, { "raven_banking", 7 }, { "raven_banking", nil, "raven_billing" }, { "raven_banking", bills = "raven_billing" } }) do
        local kinds, problems = config(function(c) c.Rights[#c.Rights + 1] = { group = "gang", name = "shop", resource = wrong } end)
        eq({ kinds.rights.known.shop, problems }, { nil, { "Config.Rights: resource of shop has to be a name or a list of names" } })
    end
end)

test("a right that is in the config twice is told by its name", function()
    local _, problems = config(function(c) table.insert(c.Rights, 1, { group = "bank", name = "bank_see", resource = "raven_banking" }) end)
    eq(problems, { "Config.Rights has bank_see twice, only the first one counts" })
end)

test("a tier that left the config counts as the last one", function()
    local kinds = config()
    eq(Kinds.tier(kinds.of.gang, "Diamond").name, "F")
end)

test("ranks manage downwards only", function()
    local kinds = config()
    local _, gang, add = world(kinds)
    local leader, deputy, other, member, spare = add(1), add(2), add(2), add(3), add(3, true)
    local kind = kinds.of.gang
    eq(Rules.above(kind, leader, deputy), true)
    eq(Rules.above(kind, deputy, other), false)
    eq(Rules.above(kind, deputy, deputy), false)
    eq(Rules.above(kind, deputy, leader), false)
    eq(Rules.above(kind, member, spare), true)
    eq(Rules.rank(kind, leader, member, 2), nil)
    eq(Rules.rank(kind, deputy, member, 2), "too_high")
    eq(Rules.rank(kind, deputy, other, 3), "too_high")
    eq(Rules.rank(kind, leader, member, 1), "bad_rank")
    eq(Rules.rank(kind, leader, member, 9), "bad_rank")
    eq(Rules.rank(kind, leader, member, 2.5), "bad_rank")
    eq(Rules.rank(kind, nil, leader, 2), "is_leader")
    eq(Rules.rank(kind, leader, spare, 2), "is_reserve")
    eq(Rules.can(kinds, gang, deputy, "kick", yes), true)
    eq(Rules.can(kinds, gang, member, "kick", yes), false)
    eq(Rules.can(kinds, gang, spare, "invite", yes), false)
end)

test("a leader changes ranks but can not give what leaders do not have", function()
    local kinds = config(function(c)
        c.Types[1].def.ranks = {
            { name = "leader", label = "Leader", rights = { "invite", "kick" } },
            { name = "member", label = "Member", rights = { "invite", "history" } },
        }
        c.Features.history = false
    end)
    local gang = { id = 1, type = "gang", tier = "A" }
    local kind = kinds.of.gang
    local function clean(v) return Text.clean(v, 1, 20) end
    local function shown(right) return Kinds.has(kinds, right, kind, kind.tiers[1], yes) end
    local out = Rules.readRanks(kinds, gang, {
        leader = { label = "Boss", rights = {} },
        member = { label = "Member", rights = { "kick", "edit", "fly" } },
    }, clean, shown)
    eq(out.leader.label, "Boss")
    eq(out.leader.rights, { invite = true, kick = true })
    --@ history is off now, so it keeps what it was
    eq(out.member, { rights = { kick = true, history = true } })
    gang.ranks = out
    eq(Rules.can(kinds, gang, { rank = 2 }, "kick", yes), true)
    eq(Rules.can(kinds, gang, { rank = 2 }, "invite", yes), false)
    eq(Rules.readRanks(kinds, gang, { leader = { label = "Leader" }, member = { label = "Member", rights = { "invite" } } }, clean, shown), nil)
end)

test("room goes to members first, then to reserves", function()
    local kinds = config(function(c)
        c.Types[1].def.tiers = { { name = "A", members = 2, reserve = 1 } }
    end)
    local book, gang, add = world(kinds)
    add(1)
    eq({ Rules.full(kinds, gang) }, { nil, false })
    local second = add(3)
    eq({ Rules.full(kinds, gang) }, { nil, true })
    add(3, true)
    eq(Rules.full(kinds, gang), "full")
    gang.most = 3
    eq({ Rules.full(kinds, gang) }, { nil, false })
    gang.most = nil
    book:dropMember(second)
    eq({ gang.main, gang.spare }, { 1, 1 })
    kinds.features.reserve = false
    add(3)
    eq(Rules.full(kinds, gang), "full")
end)

test("one gang for each character, or one of each type", function()
    local gang = { id = 5, type = "gang" }
    eq(Rules.join(gang, {}, nil, false, 100), nil)
    eq(Rules.join(gang, { { gang = 5, type = "gang" } }, nil, false, 100), "already_here")
    eq(Rules.join(gang, { { gang = 6, type = "family" } }, nil, false, 100), "in_other")
    eq(Rules.join(gang, { { gang = 6, type = "family" } }, nil, true, 100), nil)
    eq(Rules.join(gang, { { gang = 6, type = "gang" } }, nil, true, 100), "in_other")
    eq(Rules.join(gang, {}, { till = 101 }, false, 100), "must_wait")
    eq(Rules.join(gang, {}, { till = 100 }, false, 100), nil)
    eq(Rules.join(gang, {}, { till = 101 }, false, 100, true), nil)
end)

test("the book finds gangs and members and lets names go", function()
    local kinds = config()
    local book, gang, add = world(kinds)
    local leader, deputy, spare, member = add(1), add(2), add(3, true), add(3)
    eq(gang.leader, leader)
    local order = {}
    for i, m in ipairs(book:sorted(gang)) do order[i] = m.id end
    eq(order, { leader.id, deputy.id, member.id, spare.id })
    eq(book:taken("the hawks", "HWK"), "tag_taken")
    eq(book:taken("HAWKS", "ABC"), "name_taken")
    eq(book:taken("Hawks", "HWK", gang), nil)
    book:rename(gang, "Owls", "OWL")
    eq(book:taken("Hawks", "HWK"), nil)
    book:setRank(leader, 2)
    book:setRank(deputy, 1)
    eq(gang.leader, deputy)
    book:setReserve(spare, false)
    eq({ gang.main, gang.spare }, { 4, 0 })
    book:dropMember(member)
    eq(book:of(member.identifier), {})
    eq(book:memberIn(deputy.identifier, 1), deputy)
    for _, m in ipairs(book:sorted(gang)) do book:dropMember(m) end
    book:dropGang(gang, true)
    eq(book:taken("Owls", "XXX"), "name_taken")
    book:free(gang)
    eq(book:taken("Owls", "OWL"), nil)
    eq(book.kinds.gang, 0)
end)

test("a grade of the council has what the lower ones have", function()
    local jobs, problems = Council.read({ council = { [0] = { "see" }, [2] = { "add", "fly" }, [3] = "all" }, wrong = { a = {} } })
    eq(#problems, 2)
    eq(Council.rights(jobs, "council", 1), { see = true })
    eq(Council.rights(jobs, "council", 2), { see = true, add = true })
    eq(Council.rights(jobs, "council", 9).disband, true)
    eq(Council.rights(jobs, "police", 9), nil)
    eq(Council.rights(jobs, nil, nil), nil)
    eq(Council.rights(Council.read({ x = { [1] = { "add" } } }), "x", 1), nil)
    eq(Council.mask({ see = true, edit = true }), 5)
end)

local function fieldsOf(change, kind, tier)
    local kinds, problems = config(change)
    return kinds.of[kind or "gang"].tiers[tier or 1].fields, problems, kinds
end

test("out of the box the council has name, tag and colour, the gang badge and logo", function()
    local rules, problems, kinds = fieldsOf()
    eq(rules, { name = { by = "council" }, tag = { by = "council" }, color = { by = "council" }, shape = { by = "gang" }, logo = { by = "gang" } })
    eq({ problems, kinds.asks, kinds.rules }, { {}, {}, false })
    eq(fieldsOf(function(c) c.Fields = nil end), rules)
end)

test("a field takes a word or a table, and a type and a tier say only what is different", function()
    local function change(c)
        c.Fields = { name = { by = "gang", price = 500, days = 3, ask = true }, tag = "gang", color = "nobody" }
        c.Types[2].def.fields = { name = { price = 900, from = "bank" }, shape = "council" }
        c.Defaults.tiers[5].fields = { name = "council", tag = { days = 1 } }
    end
    local rules, problems, kinds = fieldsOf(change)
    eq(problems, {})
    eq({ rules.name, rules.tag, rules.color, rules.shape }, { { by = "gang", price = 500, from = "gang", days = 3, ask = true }, { by = "gang" }, { by = "nobody" }, { by = "gang" } })
    eq({ kinds.asks, kinds.rules }, { { name = true }, true })
    local family = fieldsOf(change, "family")
    eq({ family.name, family.shape }, { { by = "gang", price = 900, from = "bank", days = 3, ask = true }, { by = "council" } })
    local last = fieldsOf(change, "gang", 5)
    eq({ last.name, last.tag }, { { by = "council" }, { by = "gang", days = 1 } })
end)

test("a wrong line of a field is told and never gives more", function()
    local rules, problems = fieldsOf(function(c)
        c.Fields = {
            name = "leader", tag = { by = "gang", price = -5 }, color = { by = "gang", day = 3 }, shape = { by = "gang", ask = "yes" },
            logo = { by = "gang", from = "crypto", price = 5 }, motto = "gang",
        }
    end)
    local who = {}
    for name, rule in pairs(rules) do who[name] = rule.by end
    eq(who, { name = "nobody", tag = "council", color = "council", shape = "council", logo = "council" })
    eq(#problems, 6)
    local said = table.concat(problems, "\n")
    for _, part in ipairs({ "Config.Fields.name", "Config.Fields.tag: price", "Config.Fields.color has something that does not exist: day", "Config.Fields.shape: ask", "Config.Fields.logo: from", "motto" }) do
        eq(said:find(part, 1, true) ~= nil, true, part)
    end
    rules, problems = fieldsOf(function(c) c.Fields = "gang" end)
    for name, rule in pairs(rules) do eq({ name, rule.by }, { name, "council" }) end
    eq(#problems, 1)
    rules, problems = fieldsOf(function(c) c.Fields = { name = { by = "council", price = 5 } } end)
    eq({ rules.name, #problems }, { { by = "council" }, 1 })
end)

test("a price nobody can pay is told once, on whatever level it stands", function()
    local rules, problems = fieldsOf(function(c) c.Fields = { name = { price = 100, ask = true } } end)
    eq({ rules.name, #problems }, { { by = "council" }, 1 })
    _, problems = fieldsOf(function(c) c.Defaults.tiers[2].fields = { name = { price = 100 } } end)
    eq(#problems, 1)
    _, problems = fieldsOf(function(c)
        c.Fields = { name = { by = "gang", price = 100 } }
        for _, entry in ipairs(c.Types) do entry.def.fields = { name = "council" } end
    end)
    eq(problems, {})
end)

test("the logo settings of before count until the logo has a line", function()
    local function old(c)
        c.LogoBy = "leader"
        c.Logo = { price = 700, from = "bank", days = 2 }
        for _, name in ipairs({ "logo", "logoFee", "logoWait", "logoAsk" }) do c.Features[name] = true end
        c.Types[2].def.features = { logoFee = false }
    end
    local rules, problems = fieldsOf(old)
    eq({ rules.logo, problems }, { { by = "gang", price = 700, from = "bank", days = 2, ask = true }, {} })
    eq(fieldsOf(old, "family").logo, { by = "gang", days = 2, ask = true })
    eq(fieldsOf(function(c) old(c) c.Logo = nil end).logo, { by = "gang", price = 25000, from = "gang", days = 7, ask = true })
    eq({ fieldsOf(function(c) old(c) c.LogoBy = "council" end).logo, fieldsOf(function(c) old(c) c.LogoBy = "boss" end).logo }, { { by = "council" }, { by = "council" } })
    rules, problems = fieldsOf(function(c) old(c) c.Fields.logo = "gang" end)
    eq({ rules.logo, #problems }, { { by = "gang" }, 4 })
end)

test("a type or a tier changes one part of the old logo settings", function()
    local rules = fieldsOf(function(c)
        c.LogoBy = "leader"
        c.Features.logo, c.Features.logoFee = true, true
        c.Defaults.tiers[1].fields = { logo = { price = 5 } }
    end)
    eq(rules.logo, { by = "gang", price = 5, from = "gang" })
end)

test("several fields are one bill for each account", function()
    local rules = fieldsOf(function(c)
        c.Fields = { name = { by = "gang", price = 500 }, tag = { by = "gang", price = 30, from = "bank" }, shape = { by = "gang", price = 7 }, logo = "gang" }
    end)
    eq(GangFields.bill(rules, { name = "x", tag = "y", shape = "z", logo = "l" }), { gang = 507, bank = 30, fields = "name,shape" })
    eq({ GangFields.bill(rules, { logo = "l" }), GangFields.bill(rules, {}) }, {})
end)

test("the wait of a field is counted from its last change", function()
    local waits = GangFields.waits
    eq({ waits(1000, 7, 1000), waits(1000, 7, 1000 + 7 * 86400), waits(nil, 7, 1000), waits(1000, 0, 1000) }, { 1000 + 7 * 86400 })
    eq(waits(1000, 0.5, 1000), 1000 + 43200)
end)

test("the council has a right for each field, and those without a use are off", function()
    local jobs, problems = Council.read({ x = { [0] = { "see", "edit_color" }, [1] = "all" } })
    eq({ problems, Council.rights(jobs, "x", 0), Council.rights(jobs, "x", 1).edit_name }, { {}, { see = true, edit_color = true }, true })
    eq({ Council.field("logo"), Council.field("tier"), Council.field(5), #Council.fields() }, { "edit_logo", nil, nil, 6 })
    local _, _, kinds = fieldsOf()
    local off = Council.off(kinds)
    table.sort(off)
    eq(off, { "ask", "edit_logo", "logo", "prize" })
    _, _, kinds = fieldsOf(function(c) c.Features.logo = true c.Fields.name = { by = "gang", ask = true } end)
    eq(Council.off(kinds), { "prize", "logo" })
end)

test("the history leaves out what is off", function()
    local features = { notice = true, marks = true, protect = true, reserve = false, ranks = true, wait = true }
    eq(Deeds.of("ranks", features), { Deeds.id("rank"), Deeds.id("leader"), Deeds.id("rights") })
    eq(#Deeds.of("people", features), 5)
    eq(Deeds.name(Deeds.id("kicked")), "kicked")
    eq(Deeds.id("created"), 1)
end)

test("a wait counts days, nothing is no wait", function()
    eq(Rules.waitTill(7, 1000), 1000 + 7 * 86400)
    eq(Rules.waitTill(0, 1000), nil)
    eq(Rules.edit({ edited = 1000 }, 24, 2000), "edited_lately")
    eq(Rules.edit({ edited = 1000 }, 0, 2000), nil)
end)
