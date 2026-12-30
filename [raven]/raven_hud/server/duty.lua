--@ Two numbers for everybody: police and medics on duty. They are sent when one changed, and not more often than the config says

local Setup = HudSetup
local feature <const>, every <const> = Setup.features.duty, Setup.set.dutyEvery
local book <const> = HudDuty.new(Setup.set.duty)

local waiting, last = false, -math.huge
local sent = {}

local function send()
    waiting = false
    local police, medics = book.counts()
    if sent[1] ~= police or sent[2] ~= medics then
        sent, last = { police, medics }, GetGameTimer()
        GlobalState.hudDuty = sent
    end
end

local function changed()
    if waiting then
        return
    end
    waiting = true
    SetTimeout(math.floor(math.max(0, math.min(every, last + every - GetGameTimer()))), send)
end

if feature then
    CreateThread(function()
        Config.FrameworkDuty(function(playerId, job, onDuty)
            if book.set(playerId, job, onDuty) then
                changed()
            end
        end, function(playerId)
            if playerId and book.drop(playerId) then
                changed()
            end
        end)
        changed()
    end)
end

--@ Who is on duty in the jobs of Config.Duty. 0 and 0 while the part is turned off
---@return integer police
---@return integer medics
exports("getOnDuty", book.counts)
