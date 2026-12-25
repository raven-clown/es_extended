GangClock = {}

--@ What goes on by itself: protection, stories, and the days a disbanded gang can come back. One timer that sleeps until the next of them

local Clock = GangClock
local State, Views = GangState, GangViews
local LONGEST_MS <const> = 600000
local DAY <const> = 86400
--@ How long a purchase of another resource can still be returned
local PAID_DAYS <const> = 90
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
        State.inTurn(function()
            --@ Protected again while the ones before it were saved
            if not gang.protect or gang.protect > os.time() then
                return
            end
            gang.protect = nil
            Config.DatabaseSetGang(gang.id, { { "protect", nil } })
            if State.book.gangs[gang.id] == gang then
                Views.head(gang)
                State.tell("changed", State.info(gang), { protect = {} })
            end
        end)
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
        --@ Its vehicles first. A locked one, or a garage that does not run, holds it up
        if not Gangs.remove(id) then
            wait(now + 3600)
        end
    end
    local story = State.on("story") and GangStories.look()
    if story then
        wait(story)
    end
    if State.on("ranking") then
        wait(GangRankings.look())
    end
    local reward = State.on("prizes") and GangRewards.look()
    if reward then
        wait(reward)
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

local function saveSeen()
    local ids = {}
    for id in pairs(seen) do
        ids[#ids + 1] = id
    end
    seen = {}
    if #ids > 0 then
        Config.DatabaseSeen(ids, os.time())
    end
end

--@ Members who came or left are written down together, once a minute
function Clock.seen(member)
    seen[member.id] = true
    if not waiting then
        waiting = true
        SetTimeout(60000, function()
            waiting = false
            saveSeen()
        end)
    end
end

--@ The server stops: everybody who is here was here until now
function Clock.stop()
    for _, person in pairs(State.here) do
        for _, member in ipairs(State.book:of(person.identifier)) do
            seen[member.id] = true
        end
    end
    saveSeen()
end

function Clock.clean()
    CreateThread(function()
        Wait(LONGEST_MS)
        while true do
            for _, part in ipairs({ { "history", Config.History.days }, { "council", Config.History.council }, { "rides", Config.History.days } }) do
                local days = tonumber(part[2]) or 0
                while days > 0 do
                    local ok, rows = pcall(function()
                        local before = os.time() - math.floor(days * DAY)
                        if part[1] == "rides" then
                            return Config.DatabaseCleanRides(before, 1000)
                        end
                        return Config.DatabaseCleanHistory(part[1] == "council", before, 1000)
                    end)
                    if not ok or rows < 1000 then
                        break
                    end
                    Wait(1000)
                end
            end
            if State.on("vaultLimit") then
                pcall(Config.DatabaseCleanTook, tonumber(os.date("%Y%m%d", os.time())))
            end
            if State.on("welfare") then
                pcall(GangWelfares.clean)
            end
            if State.on("tickets") then
                pcall(Config.DatabaseCleanPaid, os.time() - PAID_DAYS * DAY)
            end
            GangLogos.sweep()
            while State.on("ranking") do
                local ok, rows = pcall(GangRankings.clean, 1000)
                if not ok or rows < 1000 then
                    break
                end
                Wait(1000)
            end
            Wait(DAY * 1000)
        end
    end)
end

return Clock
