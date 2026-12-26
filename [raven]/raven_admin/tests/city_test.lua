local started, calls, answers, here, logs, rights, errors

function GetResourceState(name) return started[name] and "started" or "missing" end

local function resource(name)
    return setmetatable({}, { __index = function(_, export)
        return function(_, ...)
            calls[#calls + 1] = { name .. "." .. export, ... }
            local value = answers[name .. "." .. export]
            if value == nil then return nil end
            if type(value) == "function" then return value(...) end
            return value
        end
    end })
end

local function boot(...)
    started, calls, answers, logs, errors = {}, {}, {}, {}, {}
    here = { ["license:aa"] = 7 }
    rights = { city = true, ["city.free"] = true, ["city.bills"] = true, ["players.offline"] = true }
    for _, name in ipairs({ ... }) do started[name] = true end
    exports = setmetatable({}, { __index = function(_, name) return resource(name) end })
    Console = { error = function(...) errors[#errors + 1] = { ... } end }
    Config = { FrameworkPlayer = function() return { job = { name = "police" } } end }
    AdminInput, Locale = nil, { CityReason = "Staff decision" }
    load_module("raven_admin/server/lib/input.lua")
    load_module("raven_admin/config/functions/config.city.server.lua")
    Config.City = {}
    AdminActions = {}
    AdminCore = {
        fail = function(why) return { ok = false, error = why } end,
        online = function(license) return here[license] end,
        reach = function(_, license)
            if license == "license:ff" then return nil, nil, "rank" end
            return license, here[license]
        end,
        log = function(_, event, title, message, target, _, _, refs) logs[#logs + 1] = { event, title, message, target, refs } end,
    }
    AdminStaff = { can = function(_, perm) return rights[perm] == true end }
    AdminPlayers = { identifier = function() return "char1:aa" end }
    AdminStore = { owns = function(_, identifier) return identifier == "char1:aa" or identifier == "char2:aa" end }
    load_module("raven_admin/server/actions/city.lua")
end

local ctx = { src = 1, license = "license:bb", role = "admin", name = "Staff" }
local function see(identifier) return AdminActions.city.run(ctx, { license = "license:aa", identifier = identifier or "char1:aa" }) end
local function act(name, more)
    local p = { license = "license:aa", identifier = "char1:aa", act = name }
    for k, v in pairs(more or {}) do p[k] = v end
    return AdminActions.cityDo.run(ctx, p)
end
local function called(name)
    local n = 0
    for _, c in ipairs(calls) do n = n + (c[1] == name and 1 or 0) end
    return n
end

test("only scripts that run and parts that are on are asked", function()
    boot("raven_phone", "raven_gangsystem")
    answers["raven_phone.getNumber"] = "0812345678"
    eq(see(), { ok = true, city = { phone = { number = "0812345678" }, gang = {} } })
    eq(AdminCore.city(), true)
    Config.City = { gang = false }
    eq(see().city.gang, nil)
    Config.City = false
    eq({ AdminCore.city(), see().city }, { false, {} })
end)

test("a script that raises an error hides nothing else", function()
    boot("raven_phone", "raven_council")
    answers["raven_phone.getNumber"] = function() error("broken") end
    eq(see().city, { phone = { failed = true }, service = {} })
    eq(#errors, 1)
end)

test("bills and accounts that can not be read are not shown as none", function()
    boot("raven_billing", "raven_banking", "raven_police")
    answers["raven_billing.getBills"], answers["raven_banking.getAccounts"] = false, false
    eq(see().city, { bills = { failed = true }, bank = { failed = true }, police = { failed = true } })
    eq(act("bill", { bill = 8 }).error, "city_gone")
    eq(called("raven_billing.cancel"), 0)
end)

test("every part reads what its script answers", function()
    boot("raven_banking", "raven_billing", "raven_police", "raven_agency", "raven_battleworld", "raven_ambulance", "raven_hold")
    answers["raven_banking.getAccounts"] = { { number = 1, name = "", label = "Main", balance = 5 } }
    answers["raven_billing.getBills"] = { { id = 8, issuer = "Mia", owed = 50, reasons = { { label = "Speeding" }, { label = "Horn" } }, created = 1 } }
    answers["raven_billing.getDebt"] = 50
    answers["raven_police.getRecord"] = { times = 1, jailed = 5, fines = 10, records = { { id = 3, kind = "charge", at = 9, charges = { "a", "b" }, fine = 10, minutes = 5 } } }
    answers["raven_police.isCuffed"], answers["raven_police.getJailTime"], answers["raven_police.isWanted"] = true, 60, false
    answers["raven_agency.getOnDuty"] = { { identifier = "char1:zz", since = 1 }, { identifier = "char1:aa", since = 2 } }
    answers["raven_agency.getHours"] = 3600
    answers["raven_battleworld.getRoom"] = { code = "K7QF", state = "running" }
    local city = see().city
    eq(city.bank, { accounts = { { number = 1, name = "Main", balance = 5 } } })
    eq(city.bills, { debt = 50, open = { { id = 8, by = "Mia", owed = 50, reason = "Speeding", more = 1, created = 1 } } })
    eq(city.police, { cuffed = true, jail = 60, times = 1, jailed = 5, fines = 10, lines = { { id = 3, at = 9, charges = 2, fine = 10, minutes = 5 } } })
    eq({ city.duty, city.match, city.medic }, { { week = 3600, since = 2 }, { code = "K7QF", running = true }, {} })
end)

test("a character who is not the one in the game is never asked for by player id", function()
    boot("raven_police", "raven_ambulance", "raven_battleworld", "raven_hold", "raven_council")
    see("char2:aa")
    eq({ called("raven_police.isCuffed"), called("raven_ambulance.getDown"), called("raven_battleworld.getRoom"), called("raven_hold.isCarrying") }, { 0, 0, 0, 0 })
    eq(act("uncuff", { identifier = "char2:aa" }).error, "offline")
    eq(called("raven_police.setCuffed"), 0)
end)

test("rights, rank and whose character it is are checked before anything happens", function()
    boot("raven_police", "raven_billing")
    answers["raven_police.release"] = true
    rights["city.free"] = nil
    eq(act("jail").error, "denied")
    rights["city.free"] = true
    eq(act("jail", { license = "license:ff" }).error, "rank")
    eq(act("jail", { identifier = "char1:zz" }).error, "bad")
    eq(act("nonsense").error, "bad")
    eq(act({}).error, "bad")
    here, rights["players.offline"] = {}, nil
    eq({ act("jail").error, see().error }, { "denied", "denied" })
    eq({ called("raven_police.release"), #logs }, { 0, 0 })
end)

test("what was done is logged with who it was, a refusal is not", function()
    boot("raven_police", "raven_council")
    local said
    answers["raven_police.release"] = function(_, options) said = options return true end
    eq(act("jail").ok, true)
    eq(said, { reason = "Staff decision" })
    eq(logs, { { "city_jail", "Let out of jail", "char1:aa", 7, nil } })
    answers["raven_council.endService"] = function() return false, "no_service" end
    eq({ act("service").error, #logs }, { "city_gone", 1 })
    eq(act("match").error, "city_off")
end)

test("only an open bill of this character can be cancelled", function()
    boot("raven_billing")
    answers["raven_billing.getBills"] = { { id = 8, owed = 50, reasons = {} } }
    answers["raven_billing.cancel"] = function() return true, 0 end
    eq({ act("bill", { bill = 9 }).error, act("bill").error, act("bill", { bill = "x" }).error }, { "city_gone", "city_gone", "city_gone" })
    eq(called("raven_billing.cancel"), 0)
    eq(act("bill", { bill = 8 }).ok, true)
    eq(logs[1], { "city_bill", "Cancel a bill", "Bill 8, 50 left to pay", 7, { "bill:8" } })
    rights["city.bills"] = nil
    eq(act("bills").error, "denied")
end)
