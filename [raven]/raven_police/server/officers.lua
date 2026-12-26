PoliceOfficers = {}

--@ The config as the server uses it, and who is on duty with a right of Config.Jobs. It is only looked at when somebody joins, leaves or
--@ changes job or duty

local Officers = PoliceOfficers

Officers.book = PoliceBook.new(Config, function(what, text)
    Console.warning("config", "%s %s", what, text)
end)

local book <const> = Officers.book
--@ { [playerId] = { identifier, name, rights } }, kept so that what goes to all of them does not ask the framework
local here, count = {}, 0
local listeners = {}

---@param run fun(playerId: integer, who: table|nil, before: table|nil)
function Officers.onChange(run)
    listeners[#listeners + 1] = run
end

local function set(playerId, who)
    local before = here[playerId]
    if not before and not who then
        return
    end
    here[playerId] = who
    count = count + (who and who.rights.take and 1 or 0) - (before and before.rights.take and 1 or 0)
    for _, run in ipairs(listeners) do
        run(playerId, who, before)
    end
end

function Officers.look(playerId)
    local player = Config.FrameworkPlayer(playerId)
    local rights = player and PoliceBook.rights(book, player.job)
    set(playerId, rights and { identifier = player.identifier, name = PoliceBook.line(player.name(), 60), rights = rights } or nil)
end

function Officers.leave(playerId)
    set(playerId, nil)
end

---@return table|nil { identifier, name, rights }
function Officers.of(playerId)
    return here[playerId]
end

function Officers.all()
    return here
end

--@ How many can go to a case right now
---@return integer
function Officers.count()
    return count
end

--@ Read fresh from the framework, for everything that is about to happen
---@param right string of PoliceRights.NAMES
---@return table|nil player nil when they may not
function Officers.may(playerId, right)
    local player = Config.FrameworkPlayer(playerId)
    local rights = player and PoliceBook.rights(book, player.job)
    return rights and rights[right] and player or nil
end

--@ Whether their job could have the right at all. Whoever asks without that did not use the menu
---@return boolean
function Officers.could(playerId, right)
    local player = Config.FrameworkPlayer(playerId)
    return player ~= nil and PoliceRights.has(book.settings.jobs, player.job.name, math.huge, right)
end

return Officers
