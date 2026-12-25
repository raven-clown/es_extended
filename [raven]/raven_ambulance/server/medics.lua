MedicMedics = {}

--@ The config as the server uses it, and who is a medic on duty right now. It is only looked at when somebody joins, leaves or changes job
--@ or duty

local Medics = MedicMedics

Medics.book = MedicBook.new(Config, function(what, text)
    Console.warning("config", "%s %s", what, text)
end)

local settings <const> = Medics.book.settings
local here, count = {}, 0
local listeners = {}

local function changed(playerId, on)
    for _, run in ipairs(listeners) do
        run(playerId, on, count)
    end
end

local function set(playerId, on)
    if (here[playerId] ~= nil) == on then
        return
    end
    here[playerId] = on or nil
    count = count + (on and 1 or -1)
    changed(playerId, on)
end

function Medics.look(playerId)
    local player = Config.FrameworkPlayer(playerId)
    set(playerId, player ~= nil and MedicSettings.isMedic(settings, player.job, player.grade, player.duty))
end

function Medics.leave(playerId)
    set(playerId, false)
end

---@return integer
function Medics.count()
    return count
end

---@return boolean
function Medics.is(playerId)
    return here[playerId] == true
end

---@return table<integer, boolean>
function Medics.all()
    return here
end

---@param run fun(playerId: integer, on: boolean, count: integer)
function Medics.onChange(run)
    listeners[#listeners + 1] = run
end

return Medics
