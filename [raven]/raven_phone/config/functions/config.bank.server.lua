--@ The bank behind the bank app. This is for raven_banking, for another bank only this file changes.
--@ The functions may wait. What can go wrong answers nil or false, a key of config.locale.lua without its bank_, and a number for its %s
local BANK <const> = "raven_banking"
local CHANNEL <const> = "phone"

Config.BankResource = BANK

---@return boolean ready
function Config.BankReady()
    return GetResourceState(BANK) == "started"
end

--@ The sign in front of an amount, for a notification
---@return string|nil sign
function Config.BankSign()
    local ok, info = pcall(function()
        return exports[BANK]:getInfo()
    end)
    return ok and info and info.currency or nil
end

--@ Everything for the first page of the app
---@return table|nil bank { accounts = { { number, name, label, color, balance }, ... }, recent = { { number, person }, ... }, sign, format, note = letters or nil }
function Config.BankLook(playerId)
    local bank = exports[BANK]
    local info, accounts, recent = bank:getInfo(), {}, {}
    for i, a in ipairs(bank:getAccounts(playerId) or {}) do
        accounts[i] = { number = a.number, name = a.name, label = a.label, color = a.color, balance = a.balance }
    end
    for i, r in ipairs(bank:getRecent(playerId) or {}) do
        recent[i] = { number = r.number, person = r.person }
    end
    return { accounts = accounts, recent = recent, sign = info.currency, format = info.format, note = info.note }
end

--@ The rows of an account of this player, the newest first. before is the id of the last row the phone has
--@ fee only when the bank keeps it with the row. raven_banking has a row of its own for it
---@return table|nil rows { { id, at, kind, amount, after, note, number, person, fee, place }, ... }
function Config.BankHistory(playerId, identifier, number, before, count)
    local account = exports[BANK]:getAccount(number)
    if not account or account.owner ~= identifier then
        return nil, "not_yours"
    end
    return exports[BANK]:getHistory(number, { before = before, count = count })
end

--@ Who gets the money, before it leaves
---@param to string|table The number of an account, or { identifier } for the main account of a character
---@param amount integer|nil
---@return table|nil { number, person, own, fee }, string|nil why, any extra
function Config.BankWho(playerId, from, to, amount)
    local who, why, extra = exports[BANK]:lookup(playerId, type(to) == "table" and "main:" .. to.identifier or to, { from = from, amount = amount, channel = CHANNEL })
    return who or nil, why, extra
end

--@ With the owner, the limits and the fee of the bank. The same ref counts once, however often it comes
---@return boolean ok, integer|string id Or why not, any extra, integer|nil fee
function Config.BankPay(playerId, from, to, amount, note, ref)
    local ok, id, extra, fee = exports[BANK]:pay(playerId, from, type(to) == "table" and "main:" .. to.identifier or to, amount, { note = note, ref = ref, channel = CHANNEL })
    return ok, id, extra, fee
end

--@ run({ identifier, number, kind, amount, after, id, note, person }) whenever money came into an account or left it. amount is below 0 when it left
function Config.BankWatch(run)
    AddEventHandler("raven_banking:changed", function(c)
        run({ identifier = c.identifier, number = c.account, kind = c.kind, amount = c.amount, after = c.after, id = c.id, note = c.note, person = c.person })
    end)
end
