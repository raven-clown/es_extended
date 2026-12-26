PoliceCount = {}

--@ Seconds that run down on the screen, in the page or in whatever Config.Hooks.Countdown shows instead

local Count, Screen = PoliceCount, PoliceScreen
local L <const> = Config.Locale

--@ { [what] = { own = true when the page shows it } }
local running = {}

---@param what string "chase" or "curfew"
function Count.stop(what)
    local mine = running[what]
    if not mine then
        return
    end
    running[what] = nil
    if mine.own then
        Screen.send("countOver", what)
        Screen.behind(what, false)
    else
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
        mine.own = not RavenHooks.ask("Countdown", false, what, { title = L.ui[what .. "_title"], text = L.ui[what .. "_text"], seconds = seconds })
        --@ The hook may have waited
        if running[what] ~= mine then
            return
        end
        if mine.own then
            Screen.send("count", { what = what, seconds = seconds })
            Screen.behind(what, true)
        end
    end
    SetTimeout(math.floor(seconds * 1000), function()
        if running[what] == mine then
            Count.stop(what)
            if done then
                done()
            end
        end
    end)
end

return Count
