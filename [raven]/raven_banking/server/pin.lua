BankPin = {}

--@ The PIN of an account. An ATM asks for it, a branch sets it. The table only has a hash with a salt, and too many wrong ones close
--@ the account at every ATM for a while, also after a restart

local Pin, Desk, Locks, Members, Number = BankPin, BankDesk, BankLocks, BankMembers, BankNumber

--@ A PIN is short, so a hash is made of a hash many times over
local ROUNDS <const> = 20
local MASK <const> = 0xFFFFFFFF

local K <const>, START <const> = {}, {}
do
    --@ The first 32 bits of the cube and square roots of the primes, as the standard has them
    local found, n = 0, 2
    while found < 64 do
        local prime = true
        for i = 2, math.floor(n ^ 0.5) do
            if n % i == 0 then
                prime = false
                break
            end
        end
        if prime then
            found = found + 1
            local cube = n ^ (1 / 3)
            K[found] = math.floor((cube - math.floor(cube)) * 2 ^ 32)
            if found <= 8 then
                local square = n ^ 0.5
                START[found] = math.floor((square - math.floor(square)) * 2 ^ 32)
            end
        end
        n = n + 1
    end
end

local function turn(x, n)
    return (x >> n | x << (32 - n)) & MASK
end

---@return string hash 64 hexadecimal letters
function Pin.sha256(text)
    local h = { table.unpack(START) }
    local whole = text .. "\128" .. ("\0"):rep((55 - #text) % 64) .. string.pack(">I8", #text * 8)
    for at = 1, #whole, 64 do
        local w = { string.unpack(">I4I4I4I4I4I4I4I4I4I4I4I4I4I4I4I4", whole, at) }
        for i = 17, 64 do
            local a, b = w[i - 15], w[i - 2]
            w[i] = (w[i - 16] + (turn(a, 7) ~ turn(a, 18) ~ a >> 3) + w[i - 7] + (turn(b, 17) ~ turn(b, 19) ~ b >> 10)) & MASK
        end
        local a, b, c, d, e, f, g, last = table.unpack(h)
        for i = 1, 64 do
            local one = last + (turn(e, 6) ~ turn(e, 11) ~ turn(e, 25)) + (e & f ~ ~e & g) + K[i] + w[i]
            local two = (turn(a, 2) ~ turn(a, 13) ~ turn(a, 22)) + (a & b ~ a & c ~ b & c)
            last, g, f, e, d, c, b, a = g, f, e, (d + one) & MASK, c, b, a, (one + two) & MASK
        end
        for i, value in ipairs({ a, b, c, d, e, f, g, last }) do
            h[i] = (h[i] + value) & MASK
        end
    end
    return ("%08x"):rep(8):format(table.unpack(h))
end

local function hashOf(salt, code)
    local value = salt .. ":" .. code
    for _ = 1, ROUNDS do
        value = Pin.sha256(value)
    end
    return value
end

---@return string what is saved
function Pin.make(code)
    local salt = Pin.sha256(("%s:%s:%s"):format(os.time(), math.random(), os.clock())):sub(1, 24)
    return salt .. "$" .. hashOf(salt, code)
end

---@return boolean
function Pin.fits(saved, code)
    local salt, hash = saved:match("^(%x+)%$(%x+)$")
    return salt ~= nil and hashOf(salt, code) == hash
end

---@return string|nil code The digits, nil when the window can not have sent it
local function read(playerId, rule, value)
    if type(value) ~= "string" or #value ~= rule.digits or not value:match("^%d+$") then
        Desk.odd(playerId, "PIN", type(value) == "string" and #value .. " letters" or type(value))
        return nil
    end
    return value
end

local function minutes(till)
    return math.max(1, math.ceil((till - os.time()) / 60))
end

--@ Whether it is the PIN of the account. Wrong ones count, wherever they are typed
---@return boolean ok, string|nil why, any
function Pin.check(playerId, session, member, player, account, value)
    local rule = Desk.rulesOf(session).features.pin
    --@ What a script sends is its own mistake, and nothing the player did
    local code = (not session.script or type(value) == "string" and #value == rule.digits and value:match("^%d+$")) and read(playerId, rule, value)
    if not code then
        return false, "refused"
    end
    return Locks.run({ "pin:" .. account.id }, function()
        local row = Config.DatabasePin(account.id)
        if not row or row.pin == "" then
            return false, "pin_missing"
        end
        if row.locked > os.time() then
            return false, "pin_locked", minutes(row.locked)
        end
        if Pin.fits(row.pin, code) then
            if row.tries > 0 then
                Config.DatabaseSaveTries(account.id, 0, 0)
            end
            return true
        end
        local tries = row.tries + 1
        if tries < rule.tries then
            Config.DatabaseSaveTries(account.id, tries, 0)
            return false, "pin_wrong", rule.tries - tries
        end
        local till = os.time() + rule.minutes * 60
        Config.DatabaseSaveTries(account.id, 0, till)
        Members.log(account, "locked", member.person.uid)
        Console.warning("pin", "%s (id %s) typed %d wrong PINs for the account %s, ATMs do not take it for %d minutes", player.name(), playerId, tries,
            Number.show(account.number, Config.NumberFormat), rule.minutes)
        return false, "pin_locked", minutes(till)
    end)
end

--@ At an ATM: the right PIN opens the account until they walk away
function Desk.does.unlock(playerId, session, member, player, number, value)
    if not Desk.rulesOf(session).features.pin or session.channel.screen ~= "atm" then
        return false, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number, nil, true)
    if not account then
        return false, why
    end
    local ok, wrong, extra = Pin.check(playerId, session, member, player, account, value)
    if not ok then
        return false, wrong, extra
    end
    session.unlocked[account.id] = true
    return true, account.number, nil, 0, 0
end

--@ At a branch: a new PIN, or none. It also opens an account that was closed by wrong ones
---@param value string "" takes it away
function Desk.does.code(playerId, session, member, player, number, value)
    local rule = Desk.rulesOf(session).features.pin
    if not rule or session.channel.screen ~= "branch" then
        return false, "not_here"
    end
    local account, why = Desk.mine(session, member, player, number, "settings")
    if not account then
        return false, why
    end
    local code = value ~= "" and read(playerId, rule, value) or nil
    if value ~= "" and not code then
        return false, "refused"
    end
    if not code and rule.must then
        return false, "pin_must"
    end
    return Locks.run({ "pin:" .. account.id }, function()
        Config.DatabaseSavePin(account.id, code and Pin.make(code) or "")
        Desk.coded(account.id, code ~= nil)
        Members.log(account, "code", member.person.uid)
        Desk.touched(account.id, playerId)
        return true, account.number, nil, 0, 0
    end)
end

return Pin
