BankHistory = {}

--@ Rows of the main accounts are collected and written together. Every other account gets its rows in the same transaction as its money,
--@ see config.database.lua. What other scripts do to the main account is added up when it is the same change again and again

local History, M = BankHistory, BankMove
local MOST <const> = 200
--@ Rows kept while the database is away
local KEEP <const> = 20000
local EVERY <const> = 5000

local rows = {}
--@ The row of an account that can still grow
local growing = {}
local last = 0
local writing = nil

--@ Has to run before anything else gets a number
function History.start(highest)
    last = math.max(last, highest)
end

--@ The next number for a move or a row
function History.stamp()
    last = M.stamp(last, os.time())
    return last
end

---@param entry table { kind, amount, after, uid, other, channel, place, x, y, note }
local function add(account, entry)
    local row = {
        account, History.stamp(), entry.kind, entry.amount, entry.after or 0, entry.uid or 0, entry.other or 0, entry.channel or 0, entry.place or "",
        entry.x or 0, entry.y or 0, entry.note or "",
    }
    if #rows >= KEEP then
        table.remove(rows, 1)
    end
    rows[#rows + 1] = row
    return row
end

function History.add(account, entry)
    growing[account] = nil
    return add(account, entry)[2]
end

--@ The next row of this account stands on its own
function History.cut(account)
    growing[account] = nil
end

--@ A change another script made. The same one again within Config.History.merge seconds is added to the row before
function History.other(account, amount, after, note)
    local now, open = os.time(), growing[account]
    if open and open.row and open.note == note and (open.row[4] < 0) == (amount < 0) and now - open.since < (tonumber(Config.History.merge) or 60) then
        open.row[4], open.row[5] = open.row[4] + amount, after
        return
    end
    growing[account] = { row = add(account, { kind = M.KIND.script, amount = amount, after = after, note = note }), note = note, since = now }
end

local function young(row)
    local open = growing[row[1]]
    return open ~= nil and open.row == row and os.time() - open.since < (tonumber(Config.History.merge) or 60)
end

--@ Takes up to MOST rows out of the list. Ones that can still grow stay when nobody needs them yet, the number keeps the order
local function pick(all)
    local part, rest = {}, {}
    for i = 1, #rows do
        local row = rows[i]
        if #part < MOST and (all or not young(row)) then
            part[#part + 1] = row
            if growing[row[1]] and growing[row[1]].row == row then
                growing[row[1]] = nil
            end
        else
            rest[#rest + 1] = row
        end
    end
    rows = rest
    return part
end

local function write(all)
    while true do
        local part = pick(all)
        if #part == 0 then
            return
        end
        local ok, problem = pcall(Config.DatabaseWriteHistory, part)
        if not ok then
            --@ Rows that were written after all are left out the next time, their number is there already
            table.move(rows, 1, #rows, #part + 1)
            table.move(part, 1, #part, 1, rows)
            Console.error("history", "%d rows could not be written, they are tried again: %s", #part, tostring(problem))
            return
        end
    end
end

--@ Writes what waits, with all the rows that can still grow too. Whoever comes while it is written waits for that first
function History.flush(all)
    while writing do
        Citizen.Await(writing)
    end
    if #rows == 0 then
        return
    end
    local done = promise.new()
    writing = done
    write(all)
    writing = nil
    done:resolve(true)
end

--@ Sends everything at once when the resource stops, there is no time to wait for answers
function History.last()
    while #rows > 0 do
        local part = pick(true)
        Citizen.CreateThreadNow(function()
            pcall(Config.DatabaseWriteHistory, part)
        end)
    end
end

function History.waiting()
    return #rows
end

CreateThread(function()
    while true do
        Wait(EVERY)
        History.flush()
    end
end)

return History
