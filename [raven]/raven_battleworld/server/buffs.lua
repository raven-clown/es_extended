BattleBuffs = {}

--@ Which buffs people in a match have, for the screen only. What a buff does is the business of the script that gives it

local Buffs, Book, State = BattleBuffs, BattleBook, BattleState

local settings <const>, on <const> = Book.settings, Book.features.buffs ~= false
--@ ms between using an item and losing it
local USED <const> = 15000
--@ { [playerId] = { [item] = GetGameTimer } }
local used = {}
--@ { [item] = place in settings.buffs }
local items = {}

for i, buff in ipairs(settings.buffs) do
    for _, item in ipairs(buff.items) do
        items[item] = i
    end
end

--@ To the own side, and to the other one when the config says so. seconds 0 takes it away
local function tell(room, person, place, seconds)
    for side = 1, 2 do
        if side == person.side or settings.enemies.buffs then
            State.tell(room, side, "raven_battleworld:buff", person.place, place, seconds)
        end
    end
    State.show(room, "raven_battleworld:buff", person.place, place, seconds)
end

---@param name string from Config.Buffs
---@param seconds number|nil the one of the config without
---@return boolean ok, string|nil why
function Buffs.set(playerId, name, seconds)
    local place = settings.buffOf[name]
    local room, person = State.inside(playerId)
    if not on then
        return false, "off"
    elseif not place then
        return false, "no_buff"
    elseif not room then
        return false, "not_inside"
    end
    seconds = tonumber(seconds) or settings.buffs[place].seconds
    if seconds ~= seconds or seconds <= 0 then
        return Buffs.clear(playerId, name)
    end
    seconds = math.min(seconds, 86400)
    person.buffs[place] = GetGameTimer() + math.floor(seconds * 1000)
    tell(room, person, place, seconds)
    return true
end

function Buffs.clear(playerId, name)
    local place = settings.buffOf[name]
    local room, person = State.inside(playerId)
    if not place or not room or not person.buffs[place] then
        return false, "not_inside"
    end
    person.buffs[place] = nil
    tell(room, person, place, 0)
    return true
end

--@ Everything that runs, for somebody who comes in
function Buffs.whole(room, viewer)
    local now = GetGameTimer()
    for _, person in ipairs(room.people) do
        if person.here and (viewer.all or person.side == viewer.side or settings.enemies.buffs) then
            for place, till in pairs(person.buffs) do
                if till > now then
                    TriggerClientEvent("raven_battleworld:buff", viewer.id, person.place, place, (till - now) / 1000)
                else
                    person.buffs[place] = nil
                end
            end
        end
    end
end

function Buffs.leave(playerId)
    used[playerId] = nil
end

if on and next(items) then
    --@ The client says that it used something. It only counts once the framework took the item away
    RegisterNetEvent(Config.EventRoute.useItem, function(item)
        local playerId = tonumber(source)
        if type(item) == "string" and items[item] and State.inside(playerId) then
            used[playerId] = used[playerId] or {}
            used[playerId][item] = GetGameTimer()
        end
    end)

    AddEventHandler(Config.EventRoute.itemRemoved, function(playerId, item)
        playerId = tonumber(playerId)
        local at = playerId and used[playerId] and used[playerId][item]
        if at then
            used[playerId][item] = nil
            if GetGameTimer() - at <= USED then
                Buffs.set(playerId, settings.buffs[items[item]].name)
            end
        end
    end)
end

return Buffs
