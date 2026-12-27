--@ Where the parts of the page of a player come from. Each block asks the raven script. Put the exports of another one in the bodies to
--@ use that instead. running = false hides the part, Config.City turns one off. who is { identifier, src = player id while they are in the game }
--@ An error hides the part too and is written to the console

local function started(name)
    return function()
        return GetResourceState(name) == "started"
    end
end

--@ Some scripts answer false or nothing while they can not read, which is not the same as an empty list
local function known(value, why)
    if not value then
        error(tostring(why or "no answer"), 0)
    end
    return value
end

--@ raven_phone lets the staff read only with staffRead in its config.features.lua. Without it nothing of the phone is on the page
local function phoneOpen()
    return GetResourceState("raven_phone") == "started" and exports.raven_phone:canStaffRead()
end

--@ "no_phone" is somebody who never had one
local function phone(value, why)
    return value or why == "no_phone" and {} or known(nil, why)
end

local CORE <const> = Config.Framework == "esx" and "es_extended" or "raven_core"

local function gangOf(gang)
    return {
        id = gang.id, type = gang.type, name = gang.name, tag = gang.tag, color = gang.color, rank = gang.rankLabel, leader = gang.isLeader or nil, reserve = gang.reserve or nil,
        members = gang.members, joined = gang.joined, left = gang.left, why = gang.why, by = gang.by, reason = gang.reason,
    }
end

Config.CityParts = {
    gang = {
        running = started("raven_gangsystem"),
        --@ id of a gang opens the logs around it, they have the link gang:<id>
        ---@param who table { identifier, src }
        ---@return table { now = gang[], past = gang[] }, the fields are in gangOf above
        read = function(who)
            local found, out = known(exports.raven_gangsystem:getPast(who.identifier)), { now = {}, past = {} }
            for i, gang in ipairs(found.now) do
                out.now[i] = gangOf(gang)
            end
            for i, gang in ipairs(found.past) do
                out.past[i] = gangOf(gang)
            end
            return out
        end,
    },
    --@ The changes of a job come from the logs and need no script
    job = {
        ---@return boolean false hides the part
        running = function()
            return true
        end,
        --@ The job they have in the game right now, nil for the saved one
        ---@param who table { identifier, src = the server id while they are in the game }
        ---@return table|nil { job, grade }
        now = function(who)
            if not who.src or GetResourceState(CORE) ~= "started" then
                return nil
            end
            local player = exports[CORE]:getSharedObject().GetPlayerFromId(who.src, { "job" })
            return player and player.job and { job = player.job.name, grade = player.job.grade } or nil
        end,
        --@ Seconds on duty between two moments, nil when nobody counts them
        ---@param who table { identifier, src }
        ---@param from integer the first moment, seconds since 1970
        ---@param to integer the last moment, seconds since 1970
        ---@return integer|nil seconds on duty, nil when nobody counts them
        duty = function(who, from, to)
            return GetResourceState("raven_agency") == "started" and exports.raven_agency:getHours(who.identifier, from, to) or nil
        end,
    },
    phone = {
        running = phoneOpen,
        ---@param who table { identifier, src }
        ---@return table { number, calls, seconds, people }, empty for somebody who never had a phone
        read = function(who)
            return phone(exports.raven_phone:getTalk(who.identifier))
        end,
    },
    calls = {
        running = phoneOpen,
        ---@param who table { identifier, src }
        ---@param options table { before = id of the last call the page has, count }
        ---@return table[] the newest first: { id, at, state = "out", "in" or "missed", number, name, identifier, seconds, hidden, removed }
        read = function(who, options)
            return phone(exports.raven_phone:getCalls(who.identifier, options))
        end,
    },
    messages = {
        running = phoneOpen,
        --@ The chats without a word of what was said
        ---@param who table { identifier, src }
        ---@return table[] the last used first: { id, kind, name, number, identifier, people, messages, last }
        list = function(who)
            return phone(exports.raven_phone:getChats(who.identifier))
        end,
        --@ image is shown on the page and has to be on this server, link opens in a tab of its own
        ---@param who table { identifier, src }
        ---@param chat string|integer the id of the chat from list
        ---@param options table { before = id of the last message the page has, count }
        ---@return table|nil the messages in rows and who is in the chat, nil when it can not be read
        read = function(who, chat, options)
            local out = exports.raven_phone:readChat(who.identifier, chat, options)
            for _, row in ipairs(out and out.rows or {}) do
                if row.picture then
                    local file = row.picture .. ".webp"
                    row.image = not out.files and "/raven_phone/p/" .. file or nil
                    row.link = out.files and out.files .. "/" .. file or nil
                    row.picture = nil
                end
            end
            return out
        end,
    },
    police = {
        running = started("raven_police"),
        ---@param who table { identifier, src }
        ---@return table { times, jailed, fines, owed, left, wanted, records }, the page leaves out what is nil
        read = function(who)
            local record = known(exports.raven_police:getRecord(who.identifier))
            local out = { times = record.times, jailed = record.jailed, fines = record.fines, owed = record.owed, left = record.left, wanted = {}, records = {} }
            for i, row in ipairs(record.wanted or {}) do
                out.wanted[i] = { kind = row.kind, reason = row.reason, at = row.at, till = row.till, by = row.byName }
            end
            for i, row in ipairs(record.records or {}) do
                out.records[i] = { id = row.id, free = row.kind == "free" or nil, at = row.at, by = row.byName, fine = row.fine, minutes = row.minutes, note = row.note, charges = #(row.charges or {}), case = row.case }
            end
            return out
        end,
    },
    money = {
        ---@return boolean false hides the part
        running = function()
            return GetResourceState("raven_banking") == "started" or GetResourceState("raven_billing") == "started"
        end,
        ---@param who table { identifier, src }
        ---@return table { accounts, bills, debt }, the page leaves out what is nil
        read = function(who)
            local out = {}
            if GetResourceState("raven_banking") == "started" then
                out.accounts = {}
                for i, account in ipairs(known(exports.raven_banking:getAccounts(who.identifier))) do
                    --@ The balance of the main account is only known while they are in the game
                    out.accounts[i] = { id = account.id, number = account.number, name = account.name ~= "" and account.name or account.label, balance = account.balance }
                end
            end
            if GetResourceState("raven_billing") == "started" then
                out.bills, out.debt = {}, exports.raven_billing:getDebt(who.identifier) or nil
                for i, bill in ipairs(known(exports.raven_billing:getBills(who.identifier, { state = "open" }))) do
                    local first = bill.reasons and bill.reasons[1]
                    out.bills[i] = { id = bill.id, agency = bill.agency, by = bill.issuer, amount = bill.amount, owed = bill.owed, at = bill.created, reason = first and first.label or bill.note }
                end
            end
            return out
        end,
    },
    vehicles = {
        running = started("raven_garage"),
        ---@param who table { identifier, src }
        ---@return table { list = { { plate, model, name, type, garage, pound, out, vid, expires, rented }, ... } }
        read = function(who)
            local out = {}
            for i, car in ipairs(exports.raven_garage:getVehicles(who.identifier) or {}) do
                out[i] = {
                    plate = car.plate, model = car.props and car.props.model, name = car.name, type = car.type, garage = car.parking, pound = car.pound,
                    out = not car.stored and not car.pound or nil, vid = car.vid and tostring(car.vid) or nil, expires = car.expires, rented = car.renter and true or nil,
                }
            end
            return { list = out }
        end,
    },
}
