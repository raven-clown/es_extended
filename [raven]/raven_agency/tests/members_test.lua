load_module("raven_agency/tests/world.lua")

--@ Who is who: chief 4, captain 3, sergeant 2, officer 1 and cadet 0 of the police, anna and ben without an agency, doc a chief of the medics
local function start(change, hooks)
    W.fresh()
    W.hooks = hooks
    for grade, name in ipairs({ "cadet", "officer", "sergeant", "captain", "chief" }) do
        W.character(name, { job = "police", grade = grade - 1 })
    end
    W.character("anna")
    W.character("ben")
    W.character("doc", { job = "ambulance", grade = 4 })
    W.boot(change)
    W.enter(1, "chief")
    W.enter(2, "captain")
    W.enter(3, "officer")
    W.enter(4, "anna")
    W.enter(5, "ben")
end

local function fine()
    eq({ W.errors, W.flags, W.console }, { {}, {}, {} })
end

local function job(identifier)
    local _, live = W.playerOf(identifier)
    local row = live or W.users[identifier]
    return { row.job, row.grade }
end

local function saved(identifier)
    return { W.users[identifier].job, W.users[identifier].grade }
end

local function number(identifier)
    return AgencyPeople.number(identifier)
end

local function kinds()
    local out = {}
    for id = 1, 100 do
        out[#out + 1] = W.log[id] and AgencyWire.KINDS[W.log[id].kind] or nil
    end
    return out
end

local function rank(id, identifier, grade, ms)
    return W.ask(id, "rank", { n = number(identifier), grade = grade }, ms) ~= false
end

local function kick(id, identifier, reason, ms)
    return W.ask(id, "kick", { n = number(identifier), reason = reason or "too late every day" }, ms) ~= false
end

test("a rank changes while somebody is here, is saved right away and is written down with who did it", function()
    start()
    eq(rank(1, "officer", 2), true)
    eq({ job("officer"), saved("officer") }, { { "police", 2 }, { "police", 2 } })
    eq(kinds(), { "rank" })
    eq({ W.log[1].by, W.log[1].about, W.log[1].a, W.log[1].b }, { "chief", "officer", 2, 1 })
    local event = W.told_all("rankChanged")[1]
    eq({ event[1], event[2], event[3].before, event[3].grade, event[3].by, event[3].playerId }, { "police", "officer", 1, 2, "chief", 3 })
    eq(W.told(3), "your_rank")
    fine()
end)

test("the same for somebody who is away, and nobody is held afterwards", function()
    start()
    eq(rank(1, "cadet", 2), true)
    eq({ saved("cadet"), kinds() }, { { "police", 2 }, { "rank" } })
    eq(next(W.holds), nil)
    local event = W.told_all("rankChanged")[1]
    eq({ event[2], event[3].playerId, event[3].grade }, { "cadet", nil, 2 })
    W.enter(9, "cadet")
    eq(job("cadet"), { "police", 2 })
    fine()
end)

test("nobody gives a rank as high as their own, takes one from somebody above, or a rank that does not exist", function()
    start()
    eq({ rank(2, "officer", 3), W.told(2) }, { false, "too_high" })
    eq({ rank(2, "officer", 4), W.told(2) }, { false, "too_high" })
    eq({ rank(2, "chief", 0), W.told(2) }, { false, "too_high" })
    eq({ rank(1, "officer", 9), W.told(1) }, { false, "no_rank" })
    eq({ rank(1, "officer", 1), W.told(1) }, { false, "same_rank" })
    eq({ rank(3, "cadet", 0), W.told(3) }, { false, "no_right" })
    eq({ W.ask(1, "rank", { n = number("officer"), grade = "2x" }), W.told(1) }, { false, "no_rank" })
    eq({ W.ask(1, "rank", { n = number("officer"), grade = 1.5 }), W.told(1) }, { false, "no_rank" })
    eq({ job("officer"), job("chief"), kinds() }, { { "police", 1 }, { "police", 4 }, {} })
    fine()
end)

test("nobody changes their own rank, and trying it is written down as a cheat", function()
    start()
    eq({ rank(2, "captain", 4), W.told(2), job("captain") }, { false, "not_self", { "police", 3 } })
    eq(#W.flags, 1)
    eq({ kick(2, "captain"), W.told(2), job("captain") }, { false, "not_self", { "police", 3 } })
end)

test("somebody of another agency can not be touched", function()
    start()
    W.enter(6, "doc")
    eq({ rank(1, "doc", 0), W.told(1) }, { false, "not_here" })
    eq({ kick(1, "doc"), W.told(1) }, { false, "not_here" })
    eq({ kick(1, "anna"), W.told(1) }, { false, "not_here" })
    eq({ job("doc"), job("anna") }, { { "ambulance", 4 }, { "unemployed", 0 } })
    fine()
end)

test("somebody without an agency gets nothing and is written down, somebody who was just thrown out is only late", function()
    start()
    eq(W.ask(4, "rank", { n = 1, grade = 1 }), false)
    eq({ #W.flags, W.told(4) }, { 1, "no_agency" })
    W.setJob(3, "unemployed", 0)
    eq(W.ask(3, "members"), false)
    eq({ #W.flags, W.told(3) }, { 1, "no_agency" })
end)

test("numbers and options that make no sense are turned down", function()
    start()
    for _, options in ipairs({ {}, { n = "x" }, { n = -1, grade = 1 }, { n = 1e9, grade = 1 }, { n = 1.5, grade = 1 }, { n = true, grade = {} } }) do
        eq(W.ask(1, "rank", options), false)
    end
    W.events["raven_agency:ask"](1, 7, 99, {})
    W.events["raven_agency:ask"](1, "a", "b", "c")
    W.events["raven_agency:ask"](1)
    W.run(300)
    eq(W.errors, {})
    eq(kinds(), {})
end)

test("a kick needs a reason, takes the job, and is told to who it is about", function()
    start()
    eq({ kick(1, "officer", " \n "), W.told(1) }, { false, "no_reason" })
    eq({ kick(1, "officer", "ab"), W.told(1) }, { false, "no_reason" })
    eq(kick(1, "officer", "never\nhere"), true)
    eq({ job("officer"), saved("officer") }, { { "unemployed", 0 }, { "unemployed", 0 } })
    eq({ kinds(), W.log[1].reason, W.log[1].b, W.told(3) }, { { "kicked" }, "never here", 1, "was_kicked" })
    local event = W.told_all("left")[1]
    eq({ event[2], event[3].how, event[3].reason, event[3].by }, { "officer", "kicked", "never here", "chief" })
    fine()
end)

test("a reason is cut between letters", function()
    start(function(config)
        config.Kick.most = 5
    end)
    eq(kick(1, "officer", ("ก"):rep(6)), true)
    eq(W.log[1].reason, ("ก"):rep(5))
end)

test("throwing out somebody who is away works, also with a job of its own for afterwards", function()
    start(function(config)
        config.Agencies.police.leave = { job = "taxi", grade = 0 }
    end)
    eq(kick(1, "cadet"), true)
    eq({ saved("cadet"), kinds() }, { { "taxi", 0 }, { "kicked" } })
    fine()
end)

test("leaving is for everybody, and gives the job of whoever is in no agency", function()
    start()
    eq(W.ask(3, "quit") ~= false, true)
    eq({ job("officer"), saved("officer"), kinds() }, { { "unemployed", 0 }, { "unemployed", 0 }, { "quit" } })
    eq(W.told_all("left")[1][3].how, "quit")
    fine()
end)

test("an admin who changes a job is seen too", function()
    start()
    W.setJob(4, "police", 1)
    W.setJob(3, "police", 3)
    W.setJob(2, "ambulance", 2)
    W.run(100)
    eq(kinds(), { "joined", "rank", "changed", "joined" })
    eq({ W.log[1].by, W.log[4].agency }, { nil, "ambulance" })
    eq(W.told_all("left")[1][3].how, "changed")
    fine()
end)

--@ Races

test("a rank that is changed at any moment of joining is the one they have and the one that is saved", function()
    for wait = 0, 120, 3 do
        start()
        W.join(9, "cadet")
        W.run(wait)
        eq(rank(1, "cadet", 2, 1000), true, "after " .. wait)
        eq({ job("cadet"), saved("cadet"), kinds() }, { { "police", 2 }, { "police", 2 }, { "rank" } }, "after " .. wait)
        W.quit(9)
        eq(saved("cadet"), { "police", 2 }, "after " .. wait)
        fine()
    end
end)

test("the same while they leave: the save of the framework never brings the old one back", function()
    for wait = 0, 120, 3 do
        start()
        W.leave(3)
        W.run(wait)
        eq(rank(1, "officer", 2, 1000), true, "after " .. wait)
        eq({ job("officer"), saved("officer"), kinds() }, { { "police", 2 }, { "police", 2 }, { "rank" } }, "after " .. wait)
        fine()
    end
end)

test("the same for a kick while they leave and come back right away", function()
    for wait = 0, 160, 4 do
        start()
        W.leave(3)
        W.join(9, "officer")
        W.run(wait)
        eq(kick(1, "officer", nil, 1500), true, "after " .. wait)
        W.run(500)
        eq({ job("officer"), saved("officer"), kinds() }, { { "unemployed", 0 }, { "unemployed", 0 }, { "kicked" } }, "after " .. wait)
        fine()
    end
end)

test("a slow database does not let somebody in between, who would be loaded with the old rank", function()
    for wait = 0, 300, 10 do
        start()
        W.slow = 80
        local a = W.start(AgencyJobs.rank, 1, "police", "cadet", 2)
        W.run(wait)
        W.join(9, "cadet")
        W.run(2000)
        eq({ a.out[1], job("cadet") }, { true, { "police", 2 } }, "after " .. wait)
        W.quit(9)
        eq(saved("cadet"), { "police", 2 }, "after " .. wait)
        fine()
    end
end)

test("two who change the same rank at once: both are checked against what is true at their turn", function()
    start()
    local a = W.start(AgencyJobs.kick, 1, "police", "cadet", "first one")
    local b = W.start(AgencyJobs.rank, 2, "police", "cadet", 1)
    W.run(1000)
    eq({ a.out[1], b.out[1], b.out[2] }, { true, false, "not_here" })
    eq({ saved("cadet"), kinds() }, { { "unemployed", 0 }, { "kicked" } })
end)

test("somebody who loses their rank while they wait does nothing any more", function()
    start()
    W.loadMs = 400
    W.join(9, "cadet")
    W.run(10)
    local a = W.start(AgencyJobs.rank, 2, "police", "cadet", 2)
    W.run(100)
    W.setJob(2, "police", 0)
    W.run(1000)
    eq({ a.out[1], a.out[2], saved("cadet") }, { false, "no_right", { "police", 0 } })
end)

test("somebody who can not be reached is given up after a while", function()
    start()
    W.loading.cadet = true
    eq({ W.call(AgencyJobs.rank, 1, "police", "cadet", 2) }, { false, "not_now" })
    eq(saved("cadet"), { "police", 0 })
end)

test("a script that stopped or a database that fails changes nothing, and nobody is held forever", function()
    for at = 1, 4 do
        for _, how in ipairs({ "before", "after" }) do
            start()
            W.steps, W.failAt, W.failHow = 0, at * 2 - 1, how
            local done = rank(1, "cadet", 2, 90000)
            W.failAt = nil
            W.run(60000)
            W.enter(9, "cadet")
            eq(job("cadet"), saved("cadet"))
            eq(job("cadet")[2] == 2, done, ("step %d %s"):format(at, how))
            eq(#kinds(), done and 1 or 0)
            eq(W.errors, {})
        end
    end
end)

test("a write that comes after everybody stopped waiting never meets somebody who is loading", function()
    start()
    W.late = 30000
    local a = W.start(AgencyJobs.rank, 1, "police", "cadet", 2)
    W.run(21000)
    eq({ a.out[1], a.out[2] }, { false, "not_now" })
    W.join(9, "cadet")
    W.run(5000)
    eq(W.players[9], nil, "still held")
    W.run(40000)
    eq({ job("cadet"), saved("cadet") }, { { "police", 2 }, { "police", 2 } })
end)

--@ Inviting

local function invite(id, target)
    return W.ask(id, "invite", { id = target }) ~= false
end

local function reply(id, yes)
    W.events["raven_agency:reply"](id, yes)
    W.run(400)
end

test("somebody who says yes is a member with the first rank, saved, and both are told", function()
    start()
    eq(invite(2, 4), true)
    eq({ job("anna"), W.last("invited", 4) }, { { "unemployed", 0 }, { "Police", "Cadet", "captain", 20, n = 4 } })
    reply(4, true)
    eq({ job("anna"), saved("anna") }, { { "police", 0 }, { "police", 0 } })
    eq({ W.told(4), W.told(2), kinds(), W.log[1].by, W.log[1].a }, { "you_joined", "said_yes", { "joined" }, "captain", 0 })
    eq(W.told_all("joined")[1][3].by, "captain")
    eq(W.last("invited", 4)[1], false)
    fine()
end)

test("a no changes nothing, and the same agency has to wait before it asks again", function()
    start()
    invite(2, 4)
    reply(4, false)
    eq({ job("anna"), W.told(2) }, { { "unemployed", 0 }, "said_no" })
    eq({ invite(2, 4), W.told(2) }, { false, "invite_wait" })
    W.seconds(60)
    eq(invite(2, 4), true)
    fine()
end)

test("without an answer it is over, and a yes that comes too late does nothing", function()
    start()
    invite(2, 4)
    W.seconds(21)
    eq(W.told(2), "no_answer")
    reply(4, true)
    eq({ job("anna"), W.told(4) }, { { "unemployed", 0 }, "no_invite" })
    reply(5, true)
    eq(job("ben"), { "unemployed", 0 })
    fine()
end)

test("who asks has to be allowed to, and only for what they may give", function()
    start(function(config)
        config.Agencies.police.start = 3
    end)
    eq({ invite(3, 4), W.told(3) }, { false, "no_right" })
    eq({ invite(2, 4), W.told(2) }, { false, "too_high" })
    eq(invite(1, 4), true)
    reply(4, true)
    eq(job("anna"), { "police", 3 })
    fine()
end)

test("nobody is asked who is a member, away, themselves, or far away when the list is all there is", function()
    start(function(config)
        config.Features.invite = { near = true, id = false }
    end)
    eq({ invite(1, 3), W.told(1) }, { false, "already" })
    eq({ invite(1, 1), W.told(1) }, { false, "not_self" })
    eq({ invite(1, 77), W.told(1) }, { false, "nobody" })
    W.players[4].coords = vector3(40.0, 0.0, 0.0)
    eq({ invite(1, 4), W.told(1) }, { false, "too_far" })
    W.players[5].bucket = 3
    eq({ invite(1, 5), W.told(1) }, { false, "too_far" })
    local around = { ids = "3,4,5" }
    eq(W.ask(1, "near", around).rows, {})
    W.players[5].bucket, W.players[4].coords = nil, vector3(4.0, 0.0, 0.0)
    eq(W.ask(1, "near", around).rows, { { 5, "ben" }, { 4, "anna" } })
    eq(W.ask(3, "near", around).rows, {})
    fine()
end)

test("somebody of another agency only when the config lets them be asked", function()
    start(function(config)
        config.Invite.poach = false
    end)
    W.enter(6, "doc")
    eq({ invite(1, 6), W.told(1) }, { false, "elsewhere" })
    start()
    W.enter(6, "doc")
    eq(invite(1, 6), true)
    reply(6, true)
    eq({ job("doc"), kinds() }, { { "police", 0 }, { "changed", "joined" } })
end)

test("two who say yes at the same moment never take the same last place", function()
    for _, slow in ipairs({ 1, 80 }) do
        start(function(config)
            config.Agencies.police.most = 6
        end)
        eq({ invite(1, 4), invite(2, 5) }, { true, true })
        W.slow = slow
        W.events["raven_agency:reply"](4, true)
        W.events["raven_agency:reply"](5, true)
        W.run(3000)
        W.slow = nil
        local members = 0
        for _, name in ipairs({ "anna", "ben" }) do
            members = members + (job(name)[1] == "police" and 1 or 0)
        end
        eq({ members, #W.call(W.out.getMembers, "police") }, { 1, 6 }, "database of " .. slow .. " ms")
        eq({ invite(1, 5), W.told(1) }, { false, "full" })
        fine()
    end
end)

test("a place counts also while a member is loading or leaving", function()
    for wait = 0, 100, 5 do
        start(function(config)
            config.Agencies.police.most = 6
        end)
        invite(1, 4)
        invite(2, 5)
        reply(4, true)
        W.leave(4)
        W.run(wait)
        reply(5, true)
        eq(job("ben"), { "unemployed", 0 }, "after " .. wait)
        eq(#W.call(W.out.getMembers, "police"), 6)
    end
end)

test("who asked was thrown out, or left the game, before the yes", function()
    start()
    invite(2, 4)
    kick(1, "captain")
    reply(4, true)
    eq({ job("anna"), W.told(4) }, { { "unemployed", 0 }, "inviter_gone" })
    invite(1, 5)
    W.quit(1)
    reply(5, true)
    eq({ job("ben"), W.told(5) }, { { "unemployed", 0 }, "inviter_gone" })
    fine()
end)

test("somebody who leaves the game with an invitation is not a member afterwards", function()
    start()
    invite(1, 4)
    W.leave(4)
    W.events["raven_agency:reply"](4, true)
    W.run(500)
    eq({ saved("anna"), W.told(1) }, { { "unemployed", 0 }, "no_answer" })
    fine()
end)

test("a yes at the moment of leaving is either saved or did not happen", function()
    for wait = 0, 60, 2 do
        start()
        invite(1, 4)
        W.events["raven_agency:reply"](4, true)
        W.run(wait)
        W.leave(4)
        W.run(20000)
        local joined = saved("anna")[1] == "police"
        eq(#kinds(), joined and 1 or 0, "after " .. wait)
    end
end)

test("only one question at a time, and a hook can turn it down", function()
    start(nil, function(hooks)
        hooks.WillInvite = function(_, target)
            return target ~= 5, "They are banned from it"
        end
    end)
    invite(1, 4)
    eq({ invite(2, 4), W.told(2) }, { false, "has_invite" })
    eq({ invite(1, 5), W.told(1) }, { false, "They are banned from it" })
    fine()
end)

--@ Switches and exports

test("what is turned off is refused, whatever the client sends", function()
    start(function(config)
        for _, name in ipairs({ "invite", "rank", "kick", "quit", "window", "history", "bank" }) do
            config.Features[name] = false
        end
    end)
    for name, options in pairs({ invite = { id = 4 }, rank = { n = number("officer"), grade = 0 }, kick = { n = number("officer"), reason = "nothing" }, quit = {}, open = {}, log = {}, bank = {} }) do
        eq(W.ask(1, name, options), false, name)
    end
    eq({ job("officer"), job("chief"), W.log }, { { "police", 1 }, { "police", 4 }, {} })
    fine()
end)

test("scripts can do all of it, by themselves or for a player who is held to the rules", function()
    start()
    eq({ W.call(W.out.setRank, "cadet", 4) }, { true })
    eq({ W.call(W.out.setRank, 3, 4, { by = 2 }) }, { false, "too_high" })
    eq({ W.call(W.out.setRank, 3, 2, { by = 1 }) }, { true })
    eq({ W.call(W.out.setRank, 3, 2, { by = 99 }) }, { false, "nobody" })
    eq({ W.call(W.out.kick, 3, { reason = "closed" }) }, { true })
    eq({ W.call(W.out.kick, "nobody at all") }, { false, "no_agency" })
    eq({ W.call(W.out.invite, nil, 4, { agency = "police", grade = 2 }) }, { true })
    eq(W.last("invited", 4)[3], false)
    reply(4, true)
    eq({ job("anna"), saved("cadet"), job("officer") }, { { "police", 2 }, { "police", 4 }, { "unemployed", 0 } })
    eq({ W.call(W.out.invite, nil, 5, { agency = "pizza" }) }, { false, "no_agency" })
    eq({ W.call(W.out.quit, 4) }, { true })
    eq({ W.out.hasRight(1, "kick"), W.out.hasRight(5, "see"), W.out.hasRight(1, "fly"), W.out.hasRight(nil, "see") }, { true, false, false, false })
    fine()
end)

test("the list of members knows who is here, by the job in memory and not the saved one", function()
    start()
    W.setJob(4, "police", 1)
    W.setJob(3, "unemployed", 0)
    local out = {}
    for _, row in ipairs(W.call(W.out.getMembers, "police")) do
        out[row.identifier] = { row.grade, row.playerId, row.onDuty }
    end
    eq(out, { cadet = { 0, nil, false }, sergeant = { 2, nil, false }, captain = { 3, 2, false }, chief = { 4, 1, false }, anna = { 1, 4, false } })
    eq(W.call(W.out.getMembers, "pizza"), nil)
    W.dead = true
    eq(W.call(W.out.getMembers, "police"), nil)
end)

test("an agency without a job is left out, and the others work", function()
    W.fresh()
    W.jobs.council = nil
    W.character("chief", { job = "police", grade = 4 })
    W.boot()
    eq(#W.console, 1)
    eq(W.console[1]:find("council", 1, true) ~= nil, true)
    W.enter(1, "chief")
    eq(W.ask(1, "open") ~= false, true)
end)
