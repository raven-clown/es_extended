PoliceCount = {}

--@ Seconds that run down on the screen, in the page or in whatever Config.Hooks.Countdown shows instead

local Count, Screen = PoliceCount, PoliceScreen
local L <const> = Config.Locale

--@ { [what] = { own = the page shows it, away = something else does, sent = the page knows } }
local running = {}

local function clear(what, mine)
    running[what] = nil
    if mine.sent then
        Screen.send("countOver", what)
    end
    if mine.own then
        Screen.behind(what, false)
    end
end

---@param what string "chase" or "curfew"
function Count.stop(what)
    local mine = running[what]
    if not mine then
        return
    end
    clear(what, mine)
    if mine.away then
        RavenHooks.run("StopCountdown", what)
    end
end

--@ The same one again starts from the beginning
---@param done fun()|nil runs when the time is over, not when it was stopped
function Count.start(what, seconds, done)
    Count.stop(what)
    local mine = {}
    running[what] = mine
    if seconds > 0 then
        mine.away = RavenHooks.ask("Countdown", false, what, { title = L.ui[what .. "_title"], text = L.ui[what .. "_text"], seconds = seconds }) and true or false
        --@ The hook may have waited
        if running[what] ~= mine then
            if mine.away and not running[what] then
                RavenHooks.run("StopCountdown", what)
            end
            return
        end
        mine.own, mine.sent = not mine.away, true
        --@ The page leaves room at the top for what somebody else shows there
        Screen.send("count", { what = what, seconds = seconds, away = mine.away or nil })
        if mine.own then
            Screen.behind(what, true)
        end
    end
    SetTimeout(math.floor(seconds * 1000), function()
        if running[what] == mine then
            clear(what, mine)
            if done then
                done()
            end
        end
    end)
end

return Count
