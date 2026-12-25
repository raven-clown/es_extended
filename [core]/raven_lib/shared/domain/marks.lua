RavenMarks = {}

--@ The rules for money on its way between a player and a table. The money of a player is in their own row, what it is for is in a
--@ table of the resource, and no single command writes both. So every payment has a row and a number, and the player carries the
--@ number in the same row as the money: whoever finds a payment that is not finished reads there whether the money moved already

local Marks = RavenMarks

--@ BEGUN     a player pays, and nobody knows yet whether the money left them
--@ OWED      a player still has to get it
--@ DONE      everything is where it belongs
--@ CANCELLED nothing was moved
--@ TURNING   only inside of one transaction, so the same step never counts twice
Marks.BEGUN, Marks.OWED, Marks.DONE, Marks.CANCELLED, Marks.TURNING = 1, 2, 3, 4, 9

--@ Numbers are the second they were made in and a counter
local STEP <const> = 100000

---@param last integer
---@param now integer seconds
---@return integer
function Marks.stamp(last, now)
    return math.max(last + 1, now * STEP)
end

function Marks.at(stamp)
    return stamp // STEP
end

function Marks.from(seconds)
    return seconds * STEP
end

--@ A player carries the number for money that left them, and the number below zero for money they got
function Marks.given(id)
    return -id
end

---@param marks integer[]
function Marks.has(marks, mark)
    for i = 1, #marks do
        if marks[i] == mark then
            return true
        end
    end
    return false
end

function Marks.without(marks, mark)
    local out = {}
    for i = 1, #marks do
        if marks[i] ~= mark then
            out[#out + 1] = marks[i]
        end
    end
    return out
end

function Marks.with(marks, mark)
    local out = Marks.without(marks, mark)
    out[#out + 1] = mark
    return out
end

--@ The marks as they come out of the database
function Marks.read(raw)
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

--@ What to do with a payment that is not finished
---@param player table { here = they are on the server, marks = what they carry there, or what their saved row says when they are not }
---@param age integer seconds since it began, or since they left
---@param patience integer seconds in which the row of somebody who left can still be saved
---@return string "credit" the money left the player, go on
---              "cancel" it never left them
---              "give" the player gets it now
---              "close" the player has it already
---              "wait" for the player, or for their row
function Marks.next(id, state, player, age, patience)
    if state == Marks.BEGUN then
        if Marks.has(player.marks, id) then
            return "credit"
        end
        return (player.here or age >= patience) and "cancel" or "wait"
    end
    if state == Marks.OWED then
        if Marks.has(player.marks, Marks.given(id)) then
            return "close"
        end
        return player.here and "give" or "wait"
    end
    return "wait"
end

return Marks
