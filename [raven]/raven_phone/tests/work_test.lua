--@ Requests to a service and work notifications without a server: the rules, what the own game knows, and the way to the scripts that keep cases

local Request = load_module("raven_phone/shared/domain/request.lua")
local Work = load_module("raven_phone/shared/domain/work.lua")

test("a_service_with_a_mistake_is_left_out_and_said", function()
    local said = {}
    local list = Request.services({
        { name = "police", number = 191, jobs = { police = "2" }, duty = true },
        { name = "Bad Name", number = "1", jobs = { a = 0 } },
        { name = "taxi", number = "11x", jobs = { taxi = 0 } },
        { name = "police", number = "192", jobs = { police = 0 } },
        { name = "other", number = "191", jobs = { police = 0 } },
        { name = "nobody", number = "193" },
        { name = "council", number = "1111", jobs = { council = 0 }, call = false, write = true },
    }, function(text) said[#said + 1] = text end)
    eq(list, {
        { name = "police", number = "191", jobs = { police = 2 }, duty = true, call = true, write = true },
        { name = "council", number = "1111", jobs = { council = 0 }, duty = false, call = false, write = true },
    })
    eq(#said, 5)
    eq(Request.services(nil), {})
end)

test("a_place_is_only_an_area_until_somebody_took_it", function()
    eq({ Request.round(1234.5, -76.0, 150) }, { 1200.0, -150.0 })
    eq({ Request.round(1234.5, -76.0, 0) }, { 1234.5, -76.0 })
    eq(Request.body(3, "1234.5 -76.0", false, 150), "1200.0 -150.0")
    eq(Request.body(3, "1234.5 -76.0", true, 150), "1234.5 -76.0")
    eq(Request.body(3, "broken", false, 150), "")
    eq(Request.body(1, "1234.5 -76.0", false, 150), "1234.5 -76.0")
end)

test("the_list_gets_the_start_of_a_long_text", function()
    eq({ Request.preview(1, "short", false, 0) }, { "short", false })
    local thai = ("ก"):rep(Request.PREVIEW + 5)
    eq({ Request.preview(1, thai, false, 0) }, { ("ก"):rep(Request.PREVIEW), true })
    eq({ Request.preview(2, "abcdefghij12 640 480 " .. thai, false, 0) }, { "abcdefghij12 640 480 " .. ("ก"):rep(Request.PREVIEW), true })
    eq({ Request.preview(2, "abcdefghij12 640 480 ", false, 0) }, { "abcdefghij12 640 480 ", false })
end)

test("what_is_off_comes_from_the_character_the_config_and_the_break", function()
    local rule = Work.rule({ off = { "others" }, locked = { "new" }, quiet = 30 })
    local work = Work.clean(nil)
    eq({ Work.bits(work, rule, "call", 100), Work.bits(work, rule, "others", 100) }, { 0, 1 })
    eq({ Work.set(work, rule, "others", 0), Work.set(work, rule, "case:rob", 6), Work.set(work, rule, "new", 1) }, { true, true, false })
    eq({ Work.set(work, rule, "call", 16), Work.set(work, rule, "call", "1"), Work.set(work, rule, "Not a key", 1) }, { false, false, false })
    eq({ Work.bits(work, rule, "others", 100), Work.bits(work, rule, "case:rob", 100) }, { 0, 6 })
    Work.pause(work, rule, true, 100)
    eq({ work.quiet, Work.bits(work, rule, "call", 1899), Work.bits(work, rule, "call", 1900), Work.bits(work, rule, "new", 200) }, { 1900, 15, 0, 0 })
    eq({ Work.wants(work, rule, "queue", 200), Work.wants(work, rule, "queue", 2000) }, { false, true })
    Work.pause(work, rule, false, 200)
    eq(work.quiet, 0)
    Work.pause(work, Work.rule({ quiet = 0 }), true, 100)
    eq(Work.bits(work, rule, "call", 4000000000 // 2), 15)
end)

test("a_character_can_not_save_rows_without_end", function()
    local work, rule = Work.clean({ rows = { new = 99, ["x y"] = 1, call = 1 }, quiet = -4 }), Work.rule(nil)
    eq(work, { rows = { call = 1 }, quiet = 0 })
    for i = 1, 100 do
        Work.set(work, rule, "case:" .. i, 1)
    end
    local count = 0
    for _ in pairs(work.rows) do
        count = count + 1
    end
    eq({ count, Work.set(work, rule, "call", 0), Work.set(work, rule, "case:200", 1) }, { Work.MOST, true, false })
end)

local time, heard = 0, 0

--@ The own game with its files, as it starts
local function game(features)
    time, heard = 1000, 0
    PhoneWork = Work
    Config = { Work = { off = { "others" }, locked = { "call" }, quiet = 60 }, Features = features or { workNotices = true }, Locale = { work_down = "Somebody is down", work_down_text = "They need a medic" } }
    function GetGameTimer() return time end
    function TriggerEvent(name) heard = heard + (name == "raven_phone:work" and 1 or 0) end
    return load_module("raven_phone/client/work.lua")
end

test("the_game_knows_its_switches_once_the_server_said_them", function()
    local Mine = game()
    eq({ Mine.known(), Mine.bits("new"), Mine.change({ "new" }, 1), Mine.page() }, { false, nil, false, nil })
    Mine.set({ new = 1, ["case:rob"] = 2 }, 0, 500)
    eq({ Mine.known(), heard, { Mine.bits("new") }, { Mine.bits("others") }, { Mine.bits("down") } }, { true, 1, { 1, 1 }, { 1, 1 }, { 0, 0 } })
    eq({ Mine.chose("case:"), Mine.chose("down") }, { true, false })
    Mine.forget()
    eq({ Mine.known(), Mine.chose("case:") }, { false, false })
end)

test("the_break_ends_by_the_clock_of_the_server", function()
    local Mine = game()
    Mine.set({ new = 2 }, 560, 500)
    eq({ { Mine.bits("new") }, { Mine.bits("call") } }, { { 15, 2 }, { 0, 0 } })
    time = time + 59000
    eq({ (Mine.bits("new")), Mine.page().now }, { 15, 559 })
    time = time + 1000
    eq({ Mine.bits("new") }, { 2, 2 })
end)

test("several_rows_change_together_or_not_at_all", function()
    local Mine = game()
    Mine.set({}, 0, 500)
    eq({ Mine.change({ "case:a", "case:b" }, 1), (Mine.bits("case:a")), (Mine.bits("case:b")), heard }, { true, 1, 1, 2 })
    eq({ Mine.change({ "case:c", "call" }, 1), (Mine.bits("case:c")), heard }, { false, 0, 2 })
end)

test("without_the_switches_everything_is_on_and_nobody_waits_for_them", function()
    local Mine = game({ workNotices = false })
    Mine.set({ new = 1 }, 0, 500)
    eq({ Mine.known(), Mine.bits("new"), heard }, { true, nil, 0 })
end)

--@ What the scripts next door answer: { [resource] = { [export] = function } }
local function neighbours(list)
    function GetResourceState(name) return list[name] and "started" or "missing" end
    exports = setmetatable({}, { __index = function(_, resource)
        return setmetatable({}, { __index = function(_, name)
            local run = list[resource] and list[resource][name]
            return run or error(("No such export %s in resource %s"):format(name, resource))
        end })
    end })
end

test("job_scripts_add_their_own_rows_and_a_missing_one_adds_none", function()
    game()
    load_module("raven_phone/config/functions/config.cases.client.lua")
    neighbours({})
    eq({ Config.WorkRows.police(), Config.WorkRows.ambulance() }, { {}, {} })
    neighbours({
        raven_police = { getKinds = function() return { { id = "rob", label = "Shop robbery" } } end },
        raven_ambulance = { getNotices = function() return { "down", "queue" } end },
    })
    eq(Config.WorkRows.police(), { { key = "case:rob", label = "Shop robbery" } })
    eq(Config.WorkRows.ambulance(), { { key = "down", label = "Somebody is down", text = "They need a medic" }, { key = "queue", label = "queue", parts = { "sound", "vibration" } } })
    neighbours({ raven_police = {}, raven_ambulance = {} })
    eq({ Config.WorkRows.police(), Config.WorkRows.ambulance() }, { {}, {} })
end)

--@ The way to the case scripts, with answers that come at once
local function cases(list)
    Config, Citizen = {}, { CreateThreadNow = function(run) run() end, Await = function(p) return p.value end }
    promise = { new = function() return { resolve = function(self, value) self.value = value end } end }
    function SetTimeout() end
    local on = {}
    function AddEventHandler(name, run) on[name] = run end
    neighbours(list)
    load_module("raven_phone/config/functions/config.cases.server.lua")
    local told = {}
    Config.CasesWatch(function(...) told[#told + 1] = { ... } end)
    return Config.Cases, function(name, ...)
        told = {}
        on[name](...)
        return told
    end
end

test("what_a_case_script_answers_is_one_of_the_words_of_the_phone", function()
    local says, asked = {}, nil
    local function answer(name)
        return function(_, ...)
            asked = { name, ... }
            return table.unpack(says)
        end
    end
    local police, medics = {}, {}
    for _, name in ipairs({ "openService", "takeCase", "leaveCase", "finishCase" }) do
        police[name] = answer(name)
    end
    for _, name in ipairs({ "openService", "acceptCase", "leaveCase", "closeCase" }) do
        medics[name] = answer(name)
    end
    local C = cases({ raven_police = police, raven_ambulance = medics })
    says = { 12, { 4 }, { "caught" } }
    eq({ C.police.open({ ref = 1 }) }, { 12, { 4 }, { "caught" } })
    eq(asked, { "openService", "police", { ref = 1 } })
    says = { true }
    eq({ (C.police.take(12, 3)), (C.ambulance.take(12, 3)) }, { true, true })
    eq(asked, { "acceptCase", 3, 12 })
    says = { false, "on_it" }
    eq({ (C.police.take(12, 3)), (C.ambulance.take(12, 3)) }, { true, true })
    for why, word in pairs({ case_gone = "gone", have_case = "busy", other = "other" }) do
        says = { false, why }
        eq({ { C.police.take(12, 3) }, { C.ambulance.take(12, 3) } }, { { false, word }, { false, word } })
    end
    says = { false, "not_turn" }
    eq({ C.ambulance.take(12, 3) }, { false, "asked" })
    says = { true }
    eq(C.police.close(12, 3, "caught"), true)
    eq(asked, { "finishCase", 3, 12, "caught" })
end)

test("a_case_script_that_is_away_or_breaks_is_no_case", function()
    local C = cases({})
    eq({ C.police.open({}), C.ambulance.open({}) }, {})
    eq({ C.police.take(1, 3) }, { false, "gone" })
    eq({ C.ambulance.take(1, 3) }, { false, "gone" })
    eq({ C.police.close(1, 3, "caught") }, { false, "gone" })
    C = cases({ raven_police = { takeCase = function() error("broken") end }, raven_ambulance = {} })
    eq({ { C.police.take(1, 3) }, C.ambulance.open({}) }, { { false, "gone" } })
end)

test("what_happens_to_a_case_reaches_the_phone", function()
    local _, fire = cases({})
    eq(fire("raven_police:caseTaken", { id = 7 }, 3), { { "police", "taken", 7, 3 } })
    eq(fire("raven_police:caseClosed", { id = 7, result = "expired" }), { { "police", "expired", 7 } })
    eq(fire("raven_police:caseClosed", { id = 7, result = "caught" }), { { "police", "closed", 7 } })
    eq(fire("raven_ambulance:taken", 3, { patients = { { id = 1 }, { id = 2 } } }), { { "ambulance", "taken", 1, 3 }, { "ambulance", "taken", 2, 3 } })
    eq(fire("raven_ambulance:closed", { id = 1, how = "nobody" }), { { "ambulance", "expired", 1 } })
    eq(fire("raven_ambulance:closed", { id = 1, how = "healed" }), { { "ambulance", "closed", 1 } })
    eq(fire("onResourceStop", "raven_ambulance"), { { "ambulance", "stopped" } })
    eq(fire("onResourceStop", "raven_skin"), {})
end)
