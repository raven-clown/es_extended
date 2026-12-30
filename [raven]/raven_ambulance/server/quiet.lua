MedicQuiet = {}

--@ Medics who turned the question of the queue off on their phone. The queue goes past them without waiting for an answer

local Quiet, Medics = MedicQuiet, MedicMedics

local features <const> = Medics.book.features
--@ { [medicId] = { off, quiet = os.time until when everything is off } }
local known = {}

---@return boolean
function Quiet.is(medicId)
    local entry = known[medicId]
    return entry ~= nil and (entry.off or entry.quiet > os.time())
end

local function read(medicId)
    CreateThread(function()
        local entry = Config.Phone.work(medicId, "queue")
        known[medicId] = Medics.is(medicId) and entry or nil
    end)
end

--@ A config folder of an older version does not have them
if features.dispatch and features.dispatch.queue and Config.Phone.work and Config.Phone.watch then
    Medics.onChange(function(medicId, on)
        known[medicId] = nil
        if on then
            read(medicId)
        end
    end)
    Config.Phone.watch(function(playerId)
        if Medics.is(playerId) then
            read(playerId)
        end
    end, function()
        known = {}
    end)
end

return Quiet
