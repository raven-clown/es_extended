ProcessLedger = {}

--@ What everybody made: a limit for the hour that only tells the staff, and one line in the logs instead of one for every round

local Ledger, Rules, Trade = ProcessLedger, ProcessRules, ProcessTrade
local MOST <const> = tonumber(Config.OutputMost)
--@ Seconds: a line covers no more than OLD, and is written once nothing was made for QUIET
local OLD <const>, QUIET <const> = 600, 60

local output = ProcessOutput.new()
--@ { [player] = { place, recipe, rounds, takes, gives, since, last, identifier } }
local tallies, sweeping = {}, false
Ledger.on = true

function Ledger.flush(playerId)
    local tally = tallies[playerId]
    tallies[playerId] = nil
    if tally and tally.place.log then
        Config.FrameworkLog("Processed", ("%s made %s out of %s at %s, %d rounds"):format(tally.name, Trade.text(tally.gives), Trade.text(tally.takes), tally.place.name, tally.rounds),
            tally.playerId, { place = tally.place.name, recipe = tally.recipe.name, rounds = tally.rounds })
    end
end

function Ledger.flushAll()
    for playerId in pairs(tallies) do
        Ledger.flush(playerId)
    end
end

--@ One look for everybody, and none while nobody made anything. Who works by hand gets one line after a quiet minute
local function sweep()
    sweeping = false
    local now = os.time()
    for playerId, tally in pairs(tallies) do
        if now - tally.last >= QUIET or now - tally.since > OLD then
            Ledger.flush(playerId)
        end
    end
    if next(tallies) then
        sweeping = true
        SetTimeout(QUIET * 1000, sweep)
    end
end

--@ Counts for the hour
---@param things integer how many were made
function Ledger.count(playerId, identifier, place, things)
    if not Ledger.on or not MOST then
        return
    end
    local now = os.time()
    local total = output.add(identifier, things, now)
    if total > MOST and output.tell(identifier, now) then
        Config.FrameworkLog("High output", ("%s made %d things in the last hour, the last ones at %s"):format(Config.FrameworkName(playerId), total, place.name), playerId,
            { place = place.name, total = total })
    end
end

function Ledger.add(playerId, identifier, place, recipe, rounds, takes, gives)
    local now, tally = os.time(), tallies[playerId]
    if tally and (tally.recipe ~= recipe or tally.identifier ~= identifier or now - tally.since > OLD) then
        Ledger.flush(playerId)
        tally = nil
    end
    if not tally then
        tally = { playerId = playerId, identifier = identifier, name = Config.FrameworkName(playerId), place = place, recipe = recipe, rounds = 0, takes = {}, gives = {}, since = now }
        tallies[playerId] = tally
        if not sweeping then
            sweeping = true
            SetTimeout(QUIET * 1000, sweep)
        end
    end
    tally.last = now
    tally.rounds = tally.rounds + rounds
    tally.takes, tally.gives = Rules.merge(tally.takes, takes), Rules.merge(tally.gives, gives)
    Ledger.count(playerId, identifier, place, Rules.total(gives))
end

function Ledger.made(identifier)
    return output.get(identifier, os.time())
end

return ProcessLedger
