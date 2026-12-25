MedicMedics = {}

--@ The config as the server uses it, and who is a medic on duty right now. It is only looked at when somebody joins, leaves or changes job
--@ or duty

local Medics = MedicMedics

Medics.book = MedicBook.new(Config, function(what, text)
    Console.warning("config", "%s %s", what, text)
end)

local settings <const> = Medics.book.settings
--@ { [playerId] = { identifier, name } }, kept so that what looks at all of them again and again does not ask the framework
local here, count = {}, 0
local listeners = {}

local function changed(playerId, on)
    for _, run in ipairs(listeners) do
        run(playerId, on, count)
    end
end

---@param who table|nil { identifier, name }, nil when they are no medic on duty
local function set(playerId, who)
    local before = here[playerId]
    here[playerId] = who
    if (before ~= nil) ~= (who ~= nil) then
        count = count + (who and 1 or -1)
        changed(playerId, who ~= nil)
    end
end

function Medics.look(playerId)
    local player = Config.FrameworkPlayer(playerId)
    local on = player ~= nil and MedicSettings.isMedic(settings, player.job, player.grade, player.duty)
    set(playerId, on and { identifier = player.identifier, name = player.name() } or nil)
end

function Medics.leave(playerId)
    set(playerId, nil)
end

---@return integer
function Medics.count()
    return count
end

---@return boolean
function Medics.is(playerId)
    return playerId ~= nil and here[playerId] ~= nil
end

---@return table<integer, table> { [playerId] = { identifier, name } }
function Medics.all()
    return here
end

---@param run fun(playerId: integer, on: boolean, count: integer)
function Medics.onChange(run)
    listeners[#listeners + 1] = run
end

return Medics
