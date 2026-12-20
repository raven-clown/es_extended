local Db = {}
LogDb = Db

local TIMEOUT <const> = 30000

---pcall for an awaited query that also gives up. oxmysql never answers when it cannot get a connection,
---which would hold the write loop until a restart. A commit that lands late shows up as a duplicate and is settled.
function Db.bounded(fn, ...)
    local answer = promise.new()
    local settled = false
    local function finish(ok, value)
        if not settled then
            settled = true
            answer:resolve({ ok, value })
        end
    end
    local args = table.pack(...)
    CreateThread(function()
        finish(pcall(fn, table.unpack(args, 1, args.n)))
    end)
    SetTimeout(TIMEOUT, function()
        finish(false, "the database did not answer")
    end)
    local out = Citizen.Await(answer)
    return out[1], out[2]
end

return Db
