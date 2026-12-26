--@ What the City tab of a player reads from other scripts, and what staff can do there. Each block talks to the raven one; put the
--@ exports of another script in the bodies to use that one instead. running = false hides the block, Config.City turns one off.
--@ who is { identifier, src = player id while this character is in the game, job = name of their job }. An error hides the block and is
--@ written to the console. The functions in act answer true when it was done, or false and why: "waits" when it was begun and ends by
--@ itself later, "poor" when there is no money to give back

local function started(name)
    return function()
        return GetResourceState(name) == "started"
    end
end

--@ The bank and the bills answer false while they can not read, which is not the same as nothing
local function known(value, why)
    if not value then
        error(tostring(why or "no answer"), 0)
    end
    return value
end

--@ What raven_billing says when a bill is not cancelled at once
local CANCEL <const> = { cancel_waits = "waits", agency_poor = "poor" }

Config.CityParts = {
    phone = {
        running = started("raven_phone"),
        read = function(who)
            return { number = exports.raven_phone:getNumber(who.identifier) }
        end,
    },
    gang = {
        running = started("raven_gangsystem"),
        read = function(who)
            local gang = exports.raven_gangsystem:getGang(who.identifier)
            return gang and { id = gang.id, tag = gang.tag, name = gang.name, rank = gang.rankLabel, leader = gang.isLeader } or {}
        end,
    },
    --@ Time on duty of the last 7 days, and since when the shift they are in runs
    duty = {
        running = started("raven_agency"),
        read = function(who)
            local now, out = os.time(), {}
            out.week = exports.raven_agency:getHours(who.identifier, now - 7 * 86400, now) or nil
            for _, row in ipairs(who.src and who.job and exports.raven_agency:getOnDuty(who.job) or {}) do
                if row.identifier == who.identifier then
                    out.since = row.since
                end
            end
            return out
        end,
    },
    shop = {
        running = started("raven_gameshop"),
        read = function(who)
            return { points = exports.raven_gameshop:getPoints(who.identifier) }
        end,
    },
    --@ Their own accounts. The balance of the main account is only there while they are in the game
    bank = {
        running = started("raven_banking"),
        read = function(who)
            local out = {}
            for i, account in ipairs(known(exports.raven_banking:getAccounts(who.identifier))) do
                out[i] = { number = account.number, name = account.name ~= "" and account.name or account.label, balance = account.balance }
            end
            return { accounts = out }
        end,
    },
    bills = {
        running = started("raven_billing"),
        read = function(who)
            local out = {}
            for i, bill in ipairs(known(exports.raven_billing:getBills(who.identifier, { state = "open" }))) do
                local first = bill.reasons and bill.reasons[1]
                --@ An invoice nobody answered yet and a bill that is being cancelled owe nothing
                out[i] = { id = bill.id, state = bill.state ~= "open" and bill.state or nil, amount = bill.amount, agency = bill.agency, by = bill.issuer, owed = bill.owed, reason = first and first.label or bill.note, more = bill.reasons and #bill.reasons - 1 or 0, created = bill.created }
            end
            return { open = out, debt = exports.raven_billing:getDebt(who.identifier) }
        end,
        act = {
            --@ What was paid goes back
            bill = function(_, reason, bill)
                local ok, why = exports.raven_billing:cancel(bill, reason)
                return ok, not ok and CANCEL[why] or nil
            end,
            --@ Nothing has to be paid any more, what was paid stays paid
            bills = function(who, reason)
                return (exports.raven_billing:clear(who.identifier, reason))
            end,
        },
    },
    police = {
        running = started("raven_police"),
        read = function(who)
            local found, record = pcall(function()
                return known(exports.raven_police:getRecord(who.identifier))
            end)
            if not found then
                Console.error("city", "police record: %s", tostring(record))
            end
            record = found and record or {}
            local out = {
                cuffed = who.src and exports.raven_police:isCuffed(who.src) or nil, jail = exports.raven_police:getJailTime(who.identifier),
                wanted = exports.raven_police:isWanted(who.identifier) or nil,
                times = record.times, jailed = record.jailed, fines = record.fines, owed = record.owed, lines = found and {} or nil,
            }
            for i, line in ipairs(record.records or {}) do
                if i > 6 then
                    break
                end
                out.lines[i] = { id = line.id, free = line.kind == "free" or nil, at = line.at, by = line.byName, charges = #(line.charges or {}), fine = line.fine, minutes = line.minutes, note = line.note }
            end
            return out
        end,
        act = {
            uncuff = function(who)
                return (exports.raven_police:setCuffed(who.src, false))
            end,
            jail = function(who, reason)
                return exports.raven_police:release(who.identifier, { reason = reason })
            end,
        },
    },
    service = {
        running = started("raven_council"),
        read = function(who)
            local service = exports.raven_council:getService(who.src or who.identifier)
            return service and { left = service.left, total = service.total, reason = service.reason, by = service.byName } or {}
        end,
        act = {
            service = function(who)
                return (exports.raven_council:endService(who.src or who.identifier))
            end,
        },
    },
    medic = {
        running = started("raven_ambulance"),
        read = function(who)
            local down = who.src and exports.raven_ambulance:getDown(who.src)
            return down and { since = down.since, called = down.called and true or nil } or {}
        end,
    },
    match = {
        running = started("raven_battleworld"),
        read = function(who)
            local room = who.src and exports.raven_battleworld:getRoom(who.src)
            return room and { code = room.code, running = room.state == "running" or nil } or {}
        end,
        act = {
            match = function(who)
                return (exports.raven_battleworld:leaveRoom(who.src))
            end,
        },
    },
    hold = {
        running = started("raven_hold"),
        read = function(who)
            return who.src and { carries = exports.raven_hold:isCarrying(who.src) or nil, carried = exports.raven_hold:isCarried(who.src) or nil } or {}
        end,
        act = {
            hold = function(who)
                return exports.raven_hold:release(who.src)
            end,
        },
    },
}
