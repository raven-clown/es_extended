GangClock = {}

--@ What ends by itself: protection, and the days a disbanded gang can come back. One timer that sleeps until the next of them

local Clock = GangClock
local State, Views = GangState, GangViews
local LONGEST_MS <const> = 600000
local DAY <const> = 86400
local turn = 0

local function look()
    local now, next = os.time(), nil
    local function wait(at)
        next = next and math.min(next, at) or at
    end
    --@ Collected first: while the database answers, other gangs can come and go
    local ended = {}
    for _, gang in pairs(State.book.gangs) do
        if gang.protect and gang.protect <= now then
            ended[#ended + 1] = gang
        elseif gang.protect then
            wait(gang.protect)
        end
    end
    for _, gang in ipairs(ended) do
        gang.protect = nil
        Config.DatabaseSetGang(gang.id, { { "protect", nil } })
        if State.book.gangs[gang.id] == gang then
            Views.head(gang)
            State.tell("changed", State.info(gang), { protect = {} })
        end
    end
    local over = {}
    for id, gang in pairs(State.gone) do
        local at = gang.gone + Config.KeepDisbanded * DAY
        if at <= now then
            over[#over + 1] = id
        else
            wait(at)
        end
    end
    for _, id in ipairs(over) do
        Gangs.remove(id)
    end
    return next
end

--@ Starts again when an end is added
function Clock.plan()
    turn = turn + 1
    local mine = turn
    CreateThread(function()
        while mine == turn do
            local ok, next = pcall(look)
            if not ok then
                Console.error("clock", "%s", tostring(next))
                next = nil
            end
            if not next then
                return
            end
            Wait(math.max(1000, math.min(LONGEST_MS, (next - os.time()) * 1000)))
        end
    end)
end

local seen, waiting = {}, false

--@ Members who left the server are written down together, once a minute
function Clock.seen(member)
    seen[#seen + 1] = member.id
    if waiting then
        return
    end
    waiting = true
    SetTimeout(60000, function()
        waiting = false
        local ids = seen
        seen = {}
        local ok, err = pcall(Config.DatabaseSeen, ids, os.time())
        if not ok then
            Console.error("clock", "%d times could not be saved: %s", #ids, tostring(err))
        end
    end)
end

function Clock.clean()
    CreateThread(function()
        Wait(LONGEST_MS)
        while true do
            for _, part in ipairs({ { false, Config.History.days }, { true, Config.History.council } }) do
                local days = tonumber(part[2]) or 0
                while days > 0 do
                    local ok, rows = pcall(Config.DatabaseCleanHistory, part[1], os.time() - math.floor(days * DAY), 1000)
                    if not ok or rows < 1000 then
                        break
                    end
                    Wait(1000)
                end
            end
            Wait(DAY * 1000)
        end
    end)
end

return Clock
