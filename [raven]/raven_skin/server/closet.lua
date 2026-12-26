SkinCloset = {}

--@ Changes characters for good. Money and clothes are two writes in the database, so a crash could fall between them. That is why the
--@ player first gets a note of what they paid for in the same row as their money. Only when that row is written, the clothes are
--@ written and the note goes away. Whoever finds a note later, after a crash or a failed write, puts the clothes on again

local Closet = SkinCloset

local SAVES <const> = 3
local STEP <const> = 1000

local turns <const> = RavenLocks.new()
--@ Players with a note whose clothes are not written yet, { [identifier] = true }
local owed, looking, last = {}, false, 0

--@ Runs one after the other for each player. Nothing in here may ask for the same player again
function Closet.turn(identifier, fn, ...)
    return turns.run({ identifier }, fn, ...)
end

local function stamp()
    last = math.max(last + 1, os.time() * STEP)
    return last
end

--@ What the account has afterwards counts, whatever the framework answers
---@return integer change
local function moved(player, account, run)
    local before = player.money(account) or 0
    local ok, err = pcall(run)
    if not ok then
        Console.error("money", "the framework could not change %s of %s: %s", account, player.identifier, tostring(err))
    end
    return (player.money(account) or 0) - before
end

local function back(player, account, amount, reason)
    if moved(player, account, function()
        player.give(account, amount, reason .. " (refund)")
    end) ~= amount then
        Console.error("money", "%d of %s could not be given back to %s", amount, account, player.identifier)
    end
end

---@return boolean done
local function pay(player, account, amount, reason)
    local paid = -moved(player, account, function()
        player.take(account, amount, reason)
    end)
    if paid == amount then
        return true
    elseif paid > 0 then
        back(player, account, paid, reason)
    end
    return false
end

local function noteId(note)
    return type(note.wait) == "table" and note.wait.id or nil
end

--@ Changes the note and looks whether it is there. Nothing waits
---@return boolean done
local function write(player, note)
    local ok, err = pcall(player.setNote, note)
    if not ok then
        Console.error("money", "the note of %s could not be written: %s", player.identifier, tostring(err))
    end
    local now = player.note()
    return noteId(now) == noteId(note) and (now.slots or 0) == (note.slots or 0)
end

--@ Saves the player until their row in the database carries the note
---@return boolean written
local function proven(identifier, id)
    for try = 1, SAVES do
        local player = Config.FrameworkPlayerOf(identifier)
        if player then
            pcall(Config.FrameworkSave, player.source)
        end
        local ok, note = pcall(Config.DatabaseNote, identifier)
        if ok and note and noteId(note) == id then
            return true
        elseif not player then
            return false
        end
        Wait(400 * try)
    end
    return false
end

local look

local function owe(identifier)
    owed[identifier] = true
    if not looking then
        looking = true
        SetTimeout((tonumber(Config.SettleSeconds) or 60) * 1000, look)
    end
end

--@ Puts on what the note says, writes it, and takes the note away
---@return boolean written
local function settle(identifier)
    local player = Config.FrameworkPlayerOf(identifier)
    local wait = player and player.note().wait
    if type(wait) ~= "table" or type(wait.skin) ~= "table" then
        return player ~= nil
    end
    local ok, worn = pcall(Config.FrameworkWear, player.source, wait.skin)
    local saved = ok and worn and select(2, pcall(Config.FrameworkSaveSkin, player.source)) == true
    if not saved then
        owe(identifier)
        return false
    end
    player = Config.FrameworkPlayerOf(identifier)
    local note = player and player.note()
    if note and noteId(note) == wait.id then
        note.wait = nil
        write(player, note)
        local playerId = player.source
        --@ The framework would write it with its next save anyway, only a crash before that would put the same clothes on once more
        CreateThread(function()
            pcall(Config.FrameworkSave, playerId)
        end)
    end
    return true
end

look = function()
    looking = false
    local list = owed
    owed = {}
    for identifier in pairs(list) do
        if Config.FrameworkPlayerOf(identifier) then
            CreateThread(function()
                Closet.turn(identifier, settle, identifier)
            end)
        end
    end
end

---@param wait table|nil The note that is there already
local function noteOf(wait, changes)
    local skin = {}
    for key, value in pairs(type(wait) == "table" and type(wait.skin) == "table" and wait.skin or {}) do
        skin[key] = value
    end
    for key, value in pairs(changes) do
        skin[key] = value
    end
    return { id = stamp(), skin = skin }
end

--@ A player came in, or raven_skin started
---@return boolean waited There was something to put on
function Closet.join(identifier)
    return Closet.turn(identifier, function()
        local player = Config.FrameworkPlayerOf(identifier)
        if not player or not player.note().wait then
            return false
        end
        settle(identifier)
        return true
    end)
end

--@ Puts something on for good that costs nothing. Inside Closet.turn
---@param changes table<string, integer>
---@return boolean done, string|nil why
function Closet.wear(player, changes)
    local note = player.note()
    if note.wait then
        --@ What is still on its way must not come back over this
        note.wait = noteOf(note.wait, changes)
        write(player, note)
        settle(player.identifier)
        return true
    end
    local ok, worn = pcall(Config.FrameworkWear, player.source, changes)
    if not ok or not worn then
        return false, "failed"
    end
    local tried, saved = pcall(Config.FrameworkSaveSkin, player.source)
    if tried and saved then
        return true
    end
    player = Config.FrameworkPlayerOf(player.identifier)
    if player then
        note = player.note()
        note.wait = noteOf(note.wait, changes)
        write(player, note)
        owe(player.identifier)
    end
    return true
end

--@ Takes the money for clothes and puts them on. Inside Closet.turn
---@param account string
---@param price integer more than 0
---@param changes table<string, integer>
---@return boolean done, string|nil why
function Closet.buy(player, account, price, changes, reason)
    local identifier = player.identifier
    local before = player.note()
    local note = { slots = before.slots, wait = noteOf(before.wait, changes) }
    --@ From here to the note nothing waits
    if not pay(player, account, price, reason) then
        return false, "failed"
    end
    if not write(player, note) then
        write(player, before)
        back(player, account, price, reason)
        return false, "failed"
    end
    if proven(identifier, note.wait.id) then
        settle(identifier)
        return true
    end
    player = Config.FrameworkPlayerOf(identifier)
    if player and noteId(player.note()) == note.wait.id then
        --@ Whatever the row says now, money and note go back together, and the next save writes both
        write(player, before)
        back(player, account, price, reason)
        return false, "database"
    end
    --@ They left. Their row has both or none of it
    return false, player and "database" or "offline"
end

--@ Money and slots are in the same row and are saved together, so a crash keeps both or none. Inside Closet.turn
---@return boolean done, string|nil why
function Closet.slot(player, account, price, reason)
    local before = player.note()
    if price > 0 and not pay(player, account, price, reason) then
        return false, "failed"
    end
    local note = player.note()
    note.slots = (note.slots or 0) + 1
    if not write(player, note) then
        write(player, before)
        if price > 0 then
            back(player, account, price, reason)
        end
        return false, "failed"
    end
    return true
end

--@ For scripts that give slots away
function Closet.slots(player, count)
    local note = player.note()
    note.slots = math.max(0, (note.slots or 0) + count)
    if note.slots == 0 then
        note.slots = nil
    end
    return write(player, note)
end

return Closet
