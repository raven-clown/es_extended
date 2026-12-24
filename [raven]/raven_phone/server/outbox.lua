PhoneOutbox = {}

--@ Messages, read marks and calls go to the database together once a second. Who gets one does not wait for that

local Outbox = PhoneOutbox

local function empty()
    return { messages = {}, calls = {}, rooms = {}, members = {} }
end

local batch = empty()
--@ What is being written and has not arrived yet
local moving = nil
local planned = false
--@ Said once and not every second until the database is back
local failing = false

Outbox.id = PhoneChat.maker(os.time(), GetGameTimer())

local function list(set)
    local out = {}
    for row in pairs(set) do
        out[#out + 1] = row
    end
    return out
end

--@ Puts back what could not be written, in front of what came since
local function back(rows, key)
    for _, row in ipairs(batch[key]) do
        rows[#rows + 1] = row
    end
    batch[key] = rows
end

local function plan()
    if planned then
        return
    end
    planned = true
    SetTimeout(Config.Messages.write, function()
        planned = false
        Outbox.flush()
    end)
end

---@return boolean written false when the database does not answer, everything waits for the next try
function Outbox.flush()
    while moving do
        Wait(5)
    end
    if #batch.messages == 0 and #batch.calls == 0 and next(batch.rooms) == nil and next(batch.members) == nil then
        return true
    end
    moving, batch = batch, empty()
    local sent = moving
    local ok, done = pcall(Config.DatabaseWrite, { messages = sent.messages, calls = sent.calls, rooms = list(sent.rooms), members = list(sent.members) })
    local first = not failing
    failing = not ok or not done
    if failing then
        if first then
            Console.error("database", "%d messages and %d calls wait, they could not be saved: %s", #sent.messages, #sent.calls, ok and "the database refused them" or tostring(done))
        end
        back(sent.messages, "messages")
        back(sent.calls, "calls")
        for row in pairs(sent.rooms) do
            batch.rooms[row] = true
        end
        for row in pairs(sent.members) do
            if not row.gone then
                batch.members[row] = true
            end
        end
        plan()
    end
    moving = nil
    return ok and done
end

function Outbox.full()
    return #batch.messages >= Config.Messages.waiting
end

function Outbox.message(row)
    batch.messages[#batch.messages + 1] = row
    plan()
end

function Outbox.call(row)
    batch.calls[#batch.calls + 1] = row
    plan()
end

function Outbox.room(row)
    batch.rooms[row] = true
    plan()
end

function Outbox.member(row)
    batch.members[row] = true
    plan()
end

--@ Somebody left a room. Waits until nothing on the way can bring them back
function Outbox.forget(row)
    row.gone = true
    batch.members[row] = nil
    while moving do
        Wait(5)
    end
    batch.members[row] = nil
end

function Outbox.waits(row)
    return batch.rooms[row] == true or batch.members[row] == true or moving ~= nil and (moving.rooms[row] == true or moving.members[row] == true)
end

return Outbox
