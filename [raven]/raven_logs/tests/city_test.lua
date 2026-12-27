local Access = load_module("raven_logs/shared/domain/access.lua")
local Career = load_module("raven_logs/shared/domain/career.lua")

local ALL <const> = { gang = true, job = true, phone = true, calls = true, messages = true, police = true, money = true, vehicles = true }
local KEYS <const> = { [""] = "the-shared-key-of-everybody", kit = "the-key-of-kit-and-nobody-else", nora = "the-key-of-nora-and-nobody", sam = "short" }

local function readers(staff, roles, parts, keys)
    return Access.readers({ roles = roles or { shared = ALL, lead = ALL, staff = { job = true } }, staff = staff, parts = parts or ALL }, function(name)
        return (keys or KEYS)[name or ""] or ""
    end)
end

test("everybody_with_a_name_has_their_own_key_and_role", function()
    local list, wrong = readers({ kit = "lead", nora = "staff" })
    eq({ #list, #wrong }, { 3, 0 })
    local kit, nora = Access.find(list, KEYS.kit), Access.find(list, KEYS.nora)
    eq({ kit.name, kit.role, kit.may.messages }, { "kit", "lead", true })
    eq({ nora.name, nora.may.job, nora.may.gang, nora.may.messages }, { "nora", true, false, false })
    eq({ Access.find(list, "x"), Access.find(list, nil), Access.find(list, "") }, {})
end)

test("the_shared_key_never_reads_messages", function()
    local list = readers({})
    local shared = Access.find(list, KEYS[""])
    eq({ shared.name, shared.may.gang, shared.may.messages }, { nil, true, false })
end)

test("a_part_that_is_off_is_off_for_everybody", function()
    local list = readers({ kit = "lead" }, nil, { gang = true, messages = false })
    eq({ list[2].may.gang, list[2].may.messages, list[2].may.job }, { true, false, false })
end)

test("what_is_written_wrong_opens_nothing_and_is_said", function()
    local list, wrong = readers({ kit = "boss", sam = "lead", nora = "shared", ["a b"] = "lead" }, { shared = ALL, lead = { gnag = true } })
    eq({ #list, #wrong }, { 1, 5 })
    local twice, why = readers({ kit = "lead", nora = "lead" }, nil, nil, { [""] = KEYS[""], kit = KEYS.kit, nora = KEYS.kit })
    eq({ #twice, #why, twice[2].name }, { 2, 1, "kit" })
    eq({ #readers({}, nil, nil, {}) }, { 0 })
end)

test("who_gave_a_job_is_found_next_to_the_change", function()
    local rows = Career.read({
        { at = 500, moved = true, job = "police", grade = 0, before = "unemployed", gradeBefore = 0 },
        { at = 900, moved = false, job = "police", grade = 2, before = "police", gradeBefore = 0 },
    }, {
        { at = 501, kind = "joined", job = "police", grade = 0, name = "Ann", identifier = "char1:ann" },
        { at = 1500, kind = "kicked", job = "police", grade = 2, name = "Bob", reason = "late" },
    })
    eq(#rows, 3)
    eq({ rows[1].how, rows[1].before, rows[1].job, rows[1].by, rows[1].reason }, { "kicked", "police", nil, "Bob", "late" })
    eq({ rows[2].kind, rows[2].by, rows[2].how }, { "rank" })
    eq({ rows[3].kind, rows[3].by, rows[3].how, rows[3].before }, { "job", "Ann", "joined", "unemployed" })
end)

test("one_change_with_several_logs_is_one_line", function()
    local hired = { { at = 100, moved = true, job = "police", grade = 1, before = "unemployed", gradeBefore = 0 } }
    local rows = Career.read(hired, { { at = 100, kind = "joined", job = "police", grade = 1 }, { at = 101, kind = "set", job = "police", name = "Boss" } })
    eq({ #rows, rows[1].how, rows[1].by }, { 1, "set", "Boss" })
    local moved = { { at = 100, moved = true, job = "taxi", grade = 0, before = "police", gradeBefore = 1 } }
    rows = Career.read(moved, { { at = 100, kind = "left", job = "police" }, { at = 100, kind = "joined", job = "taxi", name = "Zoe" } })
    eq({ #rows, rows[1].how, rows[1].by, rows[1].before }, { 1, "joined", "Zoe", "police" })
    rows = Career.read(moved, { { at = 103, kind = "joined", job = "mechanic", name = "Zoe" } })
    eq({ #rows, rows[1].job, rows[2].how }, { 2, "mechanic", nil })
end)

test("one_line_of_a_leader_belongs_to_one_change", function()
    local rows = Career.read({
        { at = 100, moved = true, job = "a", grade = 0, before = "b", gradeBefore = 0 },
        { at = 102, moved = true, job = "c", grade = 0, before = "a", gradeBefore = 0 },
    }, { { at = 101, kind = "joined", name = "Ann" } })
    eq({ #rows, (rows[1].by and 1 or 0) + (rows[2].by and 1 or 0) }, { 2, 1 })
end)

local world

local function city(config)
    world = { now = 1700000000, written = {}, asked = {}, logs = {}, running = {}, errors = {}, write = true, journal = true, waited = 0 }
    world.raven_phone = { canStaffRead = function() return true end }
    Wait = function(ms) world.waited = world.waited + ms end
    Config = {}
    os.time = function() return world.now end
    json = { decode = function(value) return value end, encode = function() return "{}" end }
    Console = { error = function(_, text, ...) world.errors[#world.errors + 1] = text:format(...) end, warning = function() end }
    GetResourceState = function(name) return world.running[name] and "started" or "missing" end
    Config.DatabaseLogsById = function() return world.stored and { {} } or {} end
    load_module("raven_logs/config/config.city.lua")
    for key, value in pairs(config or {}) do
        Config.City[key] = value
    end
    load_module("raven_logs/server/lib/id.lua")
    load_module("raven_logs/server/lib/sql.lua")
    load_module("raven_logs/server/lib/items_sql.lua")
    load_module("raven_logs/server/lib/cars_sql.lua")
    load_module("raven_logs/server/lib/history_sql.lua")
    load_module("raven_logs/config/functions/config.city.server.lua")
    People = { online = function() return nil end }
    Logs = { write = function(entry)
        world.written[#world.written + 1] = entry
        return world.write and #world.written or nil, world.journal
    end }
    Config.DatabaseQuery = function(sql, params)
        world.asked[#world.asked + 1] = { sql, params }
        if sql:find("WHERE `identifier` = ?", 1, true) then
            return params[1]:find("^char%d:") and { { license = "license:a", char_name = "Ann Lee" } } or {}
        elseif sql:find("raven_logs_vehicles", 1, true) then
            return { { vid = 7, model = "sultan" } }
        end
        local out = {}
        for _, log in ipairs(world.logs) do
            for _, name in ipairs(params[2]) do
                if log.event == name then
                    out[#out + 1] = log
                end
            end
        end
        return out
    end
    Config.DatabaseCityJob = function() return { job = "police", grade = 2 } end
    Config.DatabaseCityJobNames = function()
        return { { name = "police", label = "Police" } }, { { job = "police", grade = 2, label = "Sergeant" } }
    end
    exports = setmetatable({}, { __index = function(_, name)
        return setmetatable({}, { __index = function(_, fn)
            return function(_, ...)
                return world[name][fn](...)
            end
        end })
    end })
    load_module("raven_logs/server/city.lua")
end

local function log(second, event, data, actor, target, refs)
    return { id = LogId.floor(second), category = "x", event = event, data = { d = data, r = refs }, actor = actor, target = target, sent = 2 }
end

local LEAD <const> = { name = "kit", role = "lead", may = ALL }

test("a_part_whose_script_does_not_run_is_not_there", function()
    city()
    eq(City.may(LEAD), { job = true })
    world.running = { raven_gangsystem = true, raven_phone = true }
    eq(City.may(LEAD), { job = true, gang = true, phone = true, calls = true, messages = true })
    eq(City.may({ role = "staff", may = { gang = true } }), { gang = true })
end)

test("the_job_page_says_who_did_it", function()
    city()
    world.logs = {
        log(3000, "admin:set_job", nil, { name = "Boss", license = "license:b" }, { identifier = "char1:a" }, { "job:police" }),
        log(2000, "agency:kicked", { agency = "taxi", member = "char1:a", grade = 1, by = "char1:z" }, { char = "Zoe", identifier = "char1:z" }, { identifier = "char1:a" }),
        log(1500, "agency:kicked", { agency = "taxi", member = "char1:other", by = "char1:a" }, { identifier = "char1:a" }, { identifier = "char1:other" }),
        log(1000, "job:new", { job = "taxi", grade = 0, before = "unemployed", gradeBefore = 0 }, { identifier = "char1:a" }),
        log(1000, "agency:joined", { agency = "taxi", member = "char1:a", grade = 0 }, { identifier = "char1:a", char = "Ann" }),
    }
    local out = City.view(LEAD, { char = "char1:a" })
    local job = out.parts.job
    eq({ job.now.job, job.names.police.label, job.names.police.grades["2"] }, { "police", "Police", "Sergeant" })
    eq(#job.rows, 3)
    eq({ job.rows[1].how, job.rows[1].by, job.rows[1].job }, { "set", "Boss", "police" })
    eq({ job.rows[2].how, job.rows[2].by, job.rows[2].before }, { "kicked", "Zoe", "taxi" })
    eq({ job.rows[3].how, job.rows[3].by, job.rows[3].job }, { "joined", nil, "taxi" })
end)

test("a_part_that_can_not_say_whether_it_runs_is_off", function()
    city()
    world.running = { raven_gangsystem = true, raven_phone = true }
    world.raven_phone.canStaffRead = function() return false end
    eq(City.may(LEAD), { job = true, gang = true })
    world.raven_phone.canStaffRead = function() error("no such export") end
    eq(City.may(LEAD), { job = true, gang = true })
end)

test("a_phone_that_can_not_be_read_yet_is_not_somebody_without_one", function()
    city()
    world.running = { raven_phone = true }
    world.raven_phone.getTalk = function() return nil, "not_ready" end
    eq({ City.view(LEAD, { char = "char1:a" }).parts.phone, City.view(LEAD, { char = "char1:a" }).failed }, { nil, { "phone" } })
    world.raven_phone.getTalk = function() return nil, "no_phone" end
    eq(City.view(LEAD, { char = "char1:a" }).failed, {})
end)

test("why_somebody_was_thrown_out_is_a_field_of_the_log", function()
    city()
    local kicked = log(2000, "agency:kicked", { agency = "taxi", member = "char1:a" }, { char = "Zoe", identifier = "char1:z" }, { identifier = "char1:a" })
    kicked.data.f = { { name = "Member", value = "Ann" }, { name = "Reason", value = "asleep" } }
    world.logs = { kicked }
    eq(City.view(LEAD, { char = "char1:a" }).parts.job.rows[1].reason, "asleep")
end)

test("only_the_parts_of_the_role_are_read", function()
    city()
    world.running = { raven_gangsystem = true, raven_garage = true }
    world.raven_gangsystem = { getPast = function() error("must not be asked") end }
    world.raven_garage = { getVehicles = function()
        return { { plate = "B 1", vid = 7, stored = false, props = { model = 5 } }, { plate = "A 1", stored = true, parking = "legion" } }
    end }
    local out = City.view({ role = "staff", may = { vehicles = true } }, { char = "char1:a" })
    eq({ out.parts.gang, out.parts.job, #world.errors }, { nil, nil, 0 })
    local cars = out.parts.vehicles
    eq({ cars.count, cars.list[1].plate, cars.list[1].garage, cars.list[2].modelName, cars.list[2].out }, { 2, "A 1", "legion", "sultan", true })
    eq(City.view(LEAD, { char = "nobody" }), nil)
end)

test("one_part_that_fails_leaves_the_others", function()
    city()
    world.running = { raven_police = true }
    world.raven_police = { getRecord = function() return nil end }
    local out = City.view(LEAD, { char = "char1:a" })
    eq({ out.failed, out.parts.job ~= nil, #world.errors }, { { "police" }, true, 1 })
end)

test("many_open_bills_are_counted_and_the_first_ones_shown", function()
    city({ Rows = 5 })
    Config.CityParts.money.running = function() return true end
    Config.CityParts.money.read = function() return { bills = { { id = 1 }, { id = 2 }, { id = 3 }, { id = 4 }, { id = 5 }, { id = 6 }, { id = 7 } }, debt = 9 } end
    local money = City.view(LEAD, { char = "char1:a" }).parts.money
    eq({ #money.bills, money.open, money.debt }, { 5, 7, 9 })
end)

local function phone()
    city()
    world.running = { raven_phone = true }
    world.raven_phone = {
        canStaffRead = function() return true end,
        readChat =function(_, chat, options)
            world.options = options
            return chat == 5 and { id = 5, kind = "pair", more = false, people = { ["1"] = { name = "Ann", identifier = "char1:a" }, ["2"] = { name = "Zoe", identifier = "char1:z" } },
                rows = { { id = 90, from = 2, kind = "picture", picture = "abc" }, { id = 80, from = 1, kind = "text", text = "hi", ref = 70 } } } or nil
        end,
    }
end

test("a_chat_is_written_down_before_it_is_shown", function()
    phone()
    local out = City.chat(LEAD, { char = "char1:a", chat = "5", before = "99" })
    eq({ out.rows[1].id, out.rows[1].image, out.rows[1].picture, out.rows[2].ref }, { "90", "/raven_phone/p/abc.webp", nil, "70" })
    eq({ world.options.before, world.options.count }, { 99, 50 })
    local line = world.written[1]
    eq({ line.event, line.actor.name, line.target.identifier, line.refs, line.data.reader }, { "logs:chat_read", "kit", "char1:a", { "chat:5" }, "kit" })
    eq(line.message, "kit read the chat Zoe of Ann Lee on the log page")
end)

test("the_same_chat_is_written_down_again_after_a_while", function()
    phone()
    City.chat(LEAD, { char = "char1:a", chat = "5" })
    world.now = world.now + 599
    City.chat(LEAD, { char = "char1:a", chat = "5" })
    eq(#world.written, 1)
    City.chat({ name = "nora", may = ALL }, { char = "char1:a", chat = "5" })
    eq(#world.written, 2)
    world.now = world.now + 1
    City.chat(LEAD, { char = "char1:a", chat = "5" })
    eq(#world.written, 3)
end)

test("without_a_line_in_the_log_or_a_name_there_is_no_chat", function()
    phone()
    world.write = false
    eq((pcall(City.chat, LEAD, { char = "char1:a", chat = "5" })), false)
    eq((pcall(City.chat, LEAD, { char = "char1:a", chat = "5" })), false)
    world.write, world.journal = true, false
    eq((pcall(City.chat, LEAD, { char = "char1:a", chat = "5" })), false)
    eq(world.waited, 5000)
    world.stored = true
    eq(City.chat(LEAD, { char = "char1:a", chat = "5" }) ~= nil, true)
    world.written = {}
    eq(City.chat({ may = ALL }, { char = "char1:a", chat = "5" }), nil)
    eq(City.chat({ name = "nora", may = {} }, { char = "char1:a", chat = "5" }), nil)
    eq({ City.chat(LEAD, { char = "char1:a", chat = "6" }), City.chat(LEAD, { char = "char1:a", chat = "x" }) }, {})
    eq(#world.written, 0)
end)

test("old_numbers_come_from_the_logs", function()
    phone()
    world.raven_phone.getTalk = function() return { number = "0811111111", people = {} } end
    world.logs = { log(2000, "phone:number_changed", { before = "0822222222", after = "0811111111" }, { identifier = "char1:a" }) }
    eq(City.view(LEAD, { char = "char1:a" }).parts.phone.before, { { at = 2000, number = "0822222222", after = "0811111111" } })
end)
