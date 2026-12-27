--@ The bank behind the bank app. This is for raven_banking, for another bank only this file changes.
--@ The functions may wait. What can go wrong answers nil or false, a key of config.locale.lua without its bank_, and a number for its %s
local BANK <const> = "raven_banking"
local CHANNEL <const> = "phone"

Config.BankResource = BANK

---@return boolean ready
function Config.BankReady()
    return GetResourceState(BANK) == "started"
end

--@ How the bank writes money and numbers, for what is drawn before the bank app was opened
---@return string|nil sign, boolean envelopes Whether the bank has envelopes at the moment, string|nil format
function Config.BankSign()
    local ok, info = pcall(function()
        return exports[BANK]:getInfo()
    end)
    if not ok or not info then
        return nil, false, nil
    end
    local envelope = info.features and info.features.envelope
    return info.currency, envelope and envelope.now ~= false or false, info.format
end

--@ Everything for the first page of the app
---@param playerId integer the server id of the player
---@return table|nil bank { accounts = { { number, name, label, color, balance = nil when they may not see it }, ... }, recent = { { number, person }, ... }, sign, format, note = letters or nil,
---@   sends = false when nobody sends money by phone, typed = false when nobody types the number of an account,
---@   signs = true when there are signs to pay at, envelope = { most, shares, random, hours, own }, schedule = { daily, weekly, monthly, least },
---@   approvals = { { id, kind, number, amount, who, me, other, people, person, every, note, till }, ... } what waits for a second person.
---@   Each of the last four is missing when the bank does not have it }, string|nil why
function Config.BankLook(playerId)
    local bank = exports[BANK]
    local info, why = bank:getInfo(CHANNEL)
    if not info then
        return nil, why
    end
    local accounts, recent = {}, {}
    for _, a in ipairs(bank:getAccounts(playerId, { channel = CHANNEL }) or {}) do
        --@ One without any right is only there to pay bills from
        if not a.rights or next(a.rights) then
            accounts[#accounts + 1] = { number = a.number, name = a.name, label = a.label, color = a.color, balance = a.balance }
        end
    end
    for i, r in ipairs(bank:getRecent(playerId) or {}) do
        recent[i] = { number = r.number, person = r.person }
    end
    local has = info.features or {}
    local e, s = has.envelope, has.schedule
    return {
        accounts = accounts, recent = recent, sign = info.currency, format = info.format, note = info.note,
        sends = info.transfer ~= false, typed = has.number ~= false, signs = has.signs and true or nil,
        envelope = e and e.now ~= false and { most = e.most, shares = e.shares, random = e.random ~= false, hours = e.hours, own = e.own == true } or nil,
        schedule = s and { daily = s.daily ~= false, weekly = s.weekly ~= false, monthly = s.monthly ~= false, least = s.least } or nil,
        approvals = has.approve and (bank:getApprovals(playerId, CHANNEL) or {}) or nil,
    }
end

--@ The rows of an account of this player, the newest first. The bank looks whether they may read them. before is the id of the last row the phone has
--@ fee only when the bank keeps it with the row. raven_banking has a row of its own for it
---@param playerId integer the server id of the player
---@param number string the number of the account
---@param before integer|nil the id of the last row the phone has
---@param count integer how many
---@return table|false|nil rows { { id, at, kind, amount, after, note, number, person, fee, place }, ... }
function Config.BankHistory(playerId, number, before, count)
    return exports[BANK]:getHistory(number, { player = playerId, channel = CHANNEL, before = before, count = count })
end

local function goal(to)
    if type(to) ~= "table" then
        return to
    end
    return to.identifier and "main:" .. to.identifier or nil, to.sign
end

--@ Who gets the money, before it leaves
---@param playerId integer the server id of the player
---@param from string the number of the account it leaves
---@param to string|table The number of an account, { identifier } for the main account of a character, or { sign = place of Config.BankShop }
---@param amount integer|nil
---@return table|nil { number, person, own, fee }, string|nil why, any extra
function Config.BankWho(playerId, from, to, amount)
    local number, sign = goal(to)
    local who, why, extra = exports[BANK]:lookup(playerId, number, { from = from, amount = amount, channel = CHANNEL, sign = sign })
    return who or nil, why, extra
end

--@ With the owner, the limits and the fee of the bank. The same ref counts once, however often it comes
---@param playerId integer the server id of the player
---@param from string the number of the account it leaves
---@param to string|table like in Config.BankWho
---@param amount integer how much
---@param note string|nil what the player wrote
---@param ref string the same one never counts twice
---@return boolean ok, integer|string id The row in the history, or why not, any extra true while the bank still works on it, integer|nil fee
function Config.BankPay(playerId, from, to, amount, note, ref)
    local number, sign = goal(to)
    local ok, id, extra, fee, row = exports[BANK]:pay(playerId, from, number, amount, { note = note, ref = ref, channel = CHANNEL, sign = sign })
    return ok, ok and row or id, extra, fee
end

--@ The sign of a shop the player can pay at from where they stand. The bank looks again when the money leaves
---@param playerId integer the server id of the player
---@return table|nil sign { place, label, person, amount = the only one it takes }
function Config.BankShop(playerId)
    return exports[BANK]:getSign(playerId) or nil
end

--@ Puts money into an envelope. The same ref makes one envelope
---@param playerId integer the server id of the player
---@param from string the number of the account it leaves
---@param amount integer how much
---@param what table { shares, random, wish, design, ref }
---@return boolean ok, integer|string id Or why not, any extra true while the bank still works on it, integer|nil fee
function Config.BankWrap(playerId, from, amount, what)
    what.channel = CHANNEL
    return exports[BANK]:makeEnvelope(playerId, from, amount, what)
end

--@ Opens one for a player, who is in the chat it was sent to
---@param playerId integer the server id of the player
---@param id integer the number of the envelope
---@return boolean ok, integer|string amount Or why not, boolean|nil again They had opened it already
function Config.BankOpen(playerId, id)
    return exports[BANK]:openEnvelope(playerId, id)
end

--@ not_ready and database say that nobody knows at the moment, everything else that it is gone
---@param playerId integer the server id of the player
---@param id integer the number of the envelope
---@return table|nil envelope, string|nil why { state = "waiting", "open", "empty" or "over", left, shares, amount, random, own, mine, till, wish, design,
---@   people = { { person, amount, at, me, best }, ... } }
function Config.BankEnvelope(playerId, id)
    local envelope, why = exports[BANK]:getEnvelope(id, playerId)
    return envelope or nil, why
end

--@ A transfer that repeats, the first one goes out now
---@param playerId integer the server id of the player
---@param from string the number of the account it leaves
---@param to string|table Like Config.BankWho, but no sign
---@param amount integer how much
---@param what table { every = "daily", "weekly" or "monthly", times = 0 for without an end, note }
---@return boolean ok, integer|string id Or why not, any extra true while the bank still works on it, integer|nil next Seconds
function Config.BankRepeat(playerId, from, to, amount, what)
    local bank = exports[BANK]
    if type(to) == "table" then
        local who, why, extra = bank:lookup(playerId, (goal(to)), { channel = CHANNEL })
        if not who then
            return false, why, extra
        end
        to = who.number
    end
    what.channel = CHANNEL
    return bank:addSchedule(playerId, from, to, amount, what)
end

---@param playerId integer the server id of the player
---@param number string the number of the account
---@return table|false rows { { id, amount, number, person, who, mine, every, due, times, misses, note }, ... }, string|nil why
function Config.BankRepeats(playerId, number)
    local rows, why = exports[BANK]:getSchedules(playerId, number, CHANNEL)
    if not rows then
        return false, why
    end
    for _, row in ipairs(rows) do
        row.number = row.other
    end
    return rows
end

---@param playerId integer the server id of the player
---@param id integer the number from BankRepeats
---@return boolean ok, any why, any extra
function Config.BankRepeatStop(playerId, id)
    return exports[BANK]:stopSchedule(playerId, id, CHANNEL)
end

--@ Yes or no to something that waits for a second person
---@param playerId integer the server id of the player
---@param id integer the number of what waits
---@param yes boolean
---@return boolean ok, any why, any extra
function Config.BankAnswer(playerId, id, yes)
    return exports[BANK]:answerApproval(playerId, id, yes, CHANNEL)
end

--@ run({ identifier, number, kind, amount, after, id, note, person, own }) whenever money came into an account or left it. amount is below 0 when it left,
--@ own is true when the owner did it. run answers true when the phone tells the player, then the bank does not. It must not wait
---@param run fun(change: table): boolean|nil
function Config.BankWatch(run)
    AddEventHandler("raven_banking:changed", function(c)
        --@ The account of a job has nobody to tell
        if not c.identifier then
            return
        end
        local told = run({ identifier = c.identifier, number = c.account, kind = c.kind, amount = c.amount, after = c.after, id = c.id, note = c.note, person = c.person, own = c.own == true })
        if told then
            CancelEvent()
        end
    end)
end
