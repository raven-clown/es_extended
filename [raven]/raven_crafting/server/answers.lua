CraftAnswers = {}

--@ What another script answers. A script that stops before it answered would never let the craft end

local Answers = CraftAnswers
--@ { [promise] = { resource, stop } }
local waits = {}

---@param resource string The script behind fn
---@return boolean ok, any answer Like pcall. false when the script stopped meanwhile
function Answers.from(resource, fn, ...)
    local args = table.pack(...)
    local got, wait
    Citizen.CreateThreadNow(function()
        local answer = table.pack(pcall(fn, table.unpack(args, 1, args.n)))
        if got then
            return
        end
        got = answer
        if wait then
            waits[wait] = nil
            wait:resolve(true)
        end
    end)
    if not got then
        wait = promise.new()
        waits[wait] = {
            resource = resource,
            stop = function()
                got = { false, resource .. " stopped before it answered", n = 2 }
                wait:resolve(true)
            end,
        }
        Citizen.Await(wait)
    end
    return table.unpack(got, 1, got.n)
end

function Answers.stopped(resource)
    local gone = {}
    for wait, row in pairs(waits) do
        if row.resource == resource then
            gone[#gone + 1] = wait
        end
    end
    for _, wait in ipairs(gone) do
        local row = waits[wait]
        waits[wait] = nil
        if row then
            row.stop()
        end
    end
end
