GardenClock = {}

--@ The time of the garden in seconds. With features.offline it is the time of the machine, without it the seconds the server was off are
--@ left out. Rain is a list of times on it

local Clock = GardenClock
local features <const> = GardenSetup.features

local skipped, last = 0, 0
local open = nil
Clock.rains = {}

---@return integer
function Clock.now()
    --@ The clock of a machine can be put back. The one of the garden only goes forward
    last = math.max(last, os.time() - skipped)
    return last
end

--@ state is what the database kept
function Clock.start(state, rains)
    skipped = state.skipped
    if state.beat > 0 then
        if not features.offline then
            skipped = skipped + math.max(0, os.time() - state.beat)
        end
        last = state.beat - state.skipped
    end
    open = nil
    Clock.rains = rains
    Clock.now()
end

--@ Writes down that the server is alive, so after a crash the time goes on from here
function Clock.beat()
    local now = Clock.now()
    Config.DatabaseClock(skipped, now + skipped)
    if open then
        Config.DatabaseRain(open.from, math.max(now, open.from))
    end
end

function Clock.stop()
    local now = Clock.now()
    Config.DatabaseStopNow(skipped, now + skipped, open and { from = open.from, till = math.max(now, open.from) } or nil)
end

---@return integer since when it rains, 0 when it does not
function Clock.raining()
    return open and open.from or 0
end

---@param on boolean
---@return table|nil rain { from, till } when something changed
function Clock.rain(on)
    if on == (open ~= nil) then
        return nil
    end
    local now = Clock.now()
    if on then
        open = { from = now }
        Clock.rains[#Clock.rains + 1] = open
        return open
    end
    local over = open
    open, over.till = nil, now
    CreateThread(function()
        local ok, err = pcall(Config.DatabaseRain, over.from, over.till)
        if not ok then
            Console.error("rain", "the rain could not be written down: %s", tostring(err))
        end
    end)
    return over
end

return Clock
