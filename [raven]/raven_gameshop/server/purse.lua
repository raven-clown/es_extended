GameshopPurse = {}

--@ Points this resource keeps itself: every name in Config.Customs with saved = true

local Purse, Counters = GameshopPurse, RavenCounters
local SOON_MS <const> = 500
local MOST <const> = 4294967295
--@ A longer number is an identifier and not a player id
local ID_MOST <const> = 5
local saving = false

--@ Points are like money, so they do not wait for Config.SaveInterval. Many changes at once are one save
local function save()
    if saving then
        return
    end
    saving = true
    CreateThread(function()
        Wait(SOON_MS)
        saving = false
        Counters.flush()
    end)
end

local function saved(name)
    local custom = Config.Customs and Config.Customs[name]
    return type(custom) == "table" and custom.saved == true
end

--@ A player id, or the identifier of somebody who may not be here
---@return string|nil identifier
function Purse.identifier(who)
    if type(who) == "string" and (#who > ID_MOST or not who:match("^%d+$")) then
        return who ~= "" and who or nil
    end
    local id = math.tointeger(tonumber(who))
    local player = id and Config.FrameworkPlayer(id, true)
    return player and player.identifier or nil
end

---@return table|nil entry Waits for the database the first time
local function entryOf(who, name)
    local identifier = saved(name) and Purse.identifier(who)
    return identifier and Counters.of(identifier) or nil
end

---@return integer|nil points
function Purse.get(who, name)
    local entry = entryOf(who, name)
    return entry and (Counters.get(entry, "purse:" .. name)) or nil
end

---@param count integer Below 0 takes them
---@return integer|nil points What there is now, nil when nothing changed: too few, or not here
function Purse.add(who, name, count)
    local entry = entryOf(who, name)
    if not entry then
        return nil
    end
    --@ A mistake in an identifier would keep the points for nobody
    if type(who) == "string" and Counters.get(entry, "purse:" .. name) == 0 then
        local ok, known = pcall(Config.DatabaseKnows, Purse.identifier(who))
        if not ok or not known then
            return nil
        end
        --@ The database takes a moment, and what was loaded may be let go in it
        entry = entryOf(who, name)
        if not entry then
            return nil
        end
    end
    local points = Counters.get(entry, "purse:" .. name) + count
    if points < 0 or points > MOST then
        return nil
    end
    Counters.set(entry, "purse:" .. name, points, os.time())
    save()
    return points
end

--@ For points the database adds by itself, together with something else
---@return function|nil done Adds them here as well, call it once they are written. nil when they can not be added
function Purse.hold(who, name, count)
    local entry, key = entryOf(who, name), "purse:" .. name
    if not entry or Counters.get(entry, key) + count > MOST then
        return nil
    end
    return function()
        --@ Another entry was read after they were written, so they are in it
        if entryOf(who, name) == entry then
            Counters.set(entry, key, math.min(MOST, Counters.get(entry, key) + count), os.time())
            save()
        end
    end
end

Config.CustomActions = Config.CustomActions or {}

--@ Runs again when a set of another script brings a box a player can own
function Purse.keep()
    for name in pairs(Config.Customs or {}) do
        if saved(name) and not Config.CustomActions[name] then
            Config.CustomActions[name] = {
                get = function(playerId)
                    return Purse.get(playerId, name)
                end,
                take = function(playerId, count)
                    return Purse.add(playerId, name, -count) ~= nil
                end,
                give = function(playerId, count)
                    return Purse.add(playerId, name, count) ~= nil
                end,
            }
        end
    end
end

Purse.keep()
