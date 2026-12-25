BankMove = {}

--@ The rules for money on its way. The money of a player is in their own row, the money of an account in the table of the bank, and
--@ no single command writes both. So every move has a row of its own and a number, and the player carries the number in the same row
--@ as the money: whoever finds a move that is not finished reads from the player whether the money left or arrived already

local Move = BankMove

--@ BEGUN    a player pays, and nobody knows yet whether the money left them
--@ OWED     it left where it came from, a player still has to get it
--@ DONE     everything is where it belongs
--@ CANCELLED nothing was moved
Move.BEGUN, Move.OWED, Move.DONE, Move.CANCELLED = 1, 2, 3, 4
--@ Only inside of one transaction, so the same step never counts twice
Move.TURNING = 9

--@ What a move is. The numbers are saved, only add new ones at the end
Move.KINDS = { "deposit", "withdraw", "transfer", "open", "script", "close", "fee", "envelope", "refund", "wage", "bill" }
Move.KIND = {}
for i, name in ipairs(Move.KINDS) do
    Move.KIND[name] = i
end

--@ What happens to an account besides money. The numbers are saved, only add new ones at the end
Move.DEEDS = { "invited", "joined", "declined", "added", "changed", "removed", "left", "owner", "grade", "settings", "frozen", "thawed", "asked", "kept", "opened", "code", "locked", "approved", "denied", "payall", "schedule", "unschedule", "waits", "gone" }
Move.DEED = {}
for i, name in ipairs(Move.DEEDS) do
    Move.DEED[name] = i
end

--@ A finished move is only needed while somebody could send its reference again
Move.KEEP_DAYS = 30

--@ States of an account
Move.OPEN, Move.CLOSED, Move.PENDING = 1, 2, 3

--@ Numbers of moves and rows of the history are the second they were made in and a counter
local STEP <const> = 100000

---@param last integer
---@param now integer seconds
---@return integer
function Move.stamp(last, now)
    return math.max(last + 1, now * STEP)
end

function Move.at(stamp)
    return stamp // STEP
end

function Move.from(seconds)
    return seconds * STEP
end

--@ A player carries the number for money that left them, and the number below zero for money they got. The same player can have both,
--@ when a payment comes back
function Move.given(id)
    return -id
end

---@param marks table list of numbers
function Move.has(marks, mark)
    for i = 1, #marks do
        if marks[i] == mark then
            return true
        end
    end
    return false
end

function Move.with(marks, mark)
    local out = {}
    for i = 1, #marks do
        if marks[i] ~= mark then
            out[#out + 1] = marks[i]
        end
    end
    out[#out + 1] = mark
    return out
end

function Move.without(marks, mark)
    local out = {}
    for i = 1, #marks do
        if marks[i] ~= mark then
            out[#out + 1] = marks[i]
        end
    end
    return out
end

--@ The marks as they come out of the database
function Move.read(raw)
    local out = {}
    if type(raw) == "table" then
        for _, value in ipairs(raw) do
            local mark = math.tointeger(tonumber(value))
            if mark then
                out[#out + 1] = mark
            end
        end
    end
    return out
end

--@ What to do with a move that is not finished
---@param state integer
---@param player table { here = they are on the server, marks = what they carry there, or what their saved row says when they are not }
---@param age integer seconds since the move began
---@param patience integer seconds in which the row of somebody who left can still be saved
---@return string "credit" the money left the player, go on
---              "cancel" it never left them
---              "give" the player gets it now
---              "close" the player has it already
---              "wait" for the player, or for their row
function Move.next(id, state, player, age, patience)
    if state == Move.BEGUN then
        if player.marks and Move.has(player.marks, id) then
            return "credit"
        end
        if player.here or age >= patience then
            return "cancel"
        end
        return "wait"
    end
    if state == Move.OWED then
        if player.marks and Move.has(player.marks, Move.given(id)) then
            return "close"
        end
        return player.here and "give" or "wait"
    end
    return "wait"
end

return Move
