BattleGear = {}

--@ Kits of a room: handed out when somebody comes in, filled up with each round, and taken back when they go. The note about what was
--@ theirs is in the same row as their weapons, so a crash at any moment leaves one or the other, never both

local Gear, Book, State, Kits = BattleGear, BattleBook, BattleState, BattleKits

local features <const>, settings <const> = Book.features, Book.settings
--@ ms between an empty hand and the change. Their game still says how much ammo is left for a moment
local EMPTY <const> = 1500

--@ { [playerId] = {} } the last thing that was asked for, only that one still counts
local turns = {}

---@return table|nil kit
function Gear.of(room)
    return features.kits and room.terms.weapons == 3 and settings.kits[room.terms.kit] or nil
end

local function vanished(playerId, code, names)
    if #names > 0 then
        local player = Config.FrameworkPlayer(playerId)
        local list = table.concat(names, ", ")
        Console.warning("kits", "%s (id %s) does not have %s of the kit any more", player and player.name() or "?", playerId, list)
        Config.FrameworkLog("Kit weapon gone", list, playerId, { { name = "Code", value = code or "" } })
    end
end

local function noteOf(playerId)
    return Kits.note(Config.FrameworkKitNote(playerId))
end

local function restore(playerId, note)
    local change, gone = Kits.back(Config.FrameworkArms(playerId), note, Config.FrameworkUsedUp)
    Config.FrameworkArmsChange(playerId, change, false)
    vanished(playerId, nil, gone)
end

local function fill(playerId, room, keep)
    local kit, note = Gear.of(room), noteOf(playerId)
    if note and note.kit ~= kit.name then
        restore(playerId, note)
        note = nil
    end
    local change, gone
    note, change, gone = Kits.fill(kit, Config.FrameworkArms(playerId), note, Config.FrameworkUsedUp, keep)
    Config.FrameworkArmsChange(playerId, change, note)
    vanished(playerId, room.code, gone)
end

local function later(playerId, run)
    local mine = {}
    turns[playerId] = mine
    TriggerClientEvent("raven_battleworld:empty", playerId)
    SetTimeout(EMPTY, function()
        if turns[playerId] == mine then
            turns[playerId] = nil
            if Config.FrameworkPlayer(playerId) then
                run()
            end
        end
    end)
end

--@ Whether something of the kit is missing
---@return boolean
function Gear.wants(room, person)
    local kit = Gear.of(room)
    return kit ~= nil and (noteOf(person.id) == nil or Kits.wants(kit, Config.FrameworkArms(person.id)))
end

---@return boolean
function Gear.has(room, name)
    for _, weapon in ipairs((Gear.of(room) or { weapons = {} }).weapons) do
        if weapon.name == name then
            return true
        end
    end
    return false
end

--@ Gives somebody in the match the kit, or fills it up
---@param keep boolean|nil an own weapon that is gone comes back in the end as well
function Gear.give(room, person, keep)
    if not Gear.wants(room, person) then
        return
    end
    local playerId = person.id
    later(playerId, function()
        if person.id == playerId and person.here and State.of(playerId) == room then
            fill(playerId, room, keep)
        end
    end)
end

--@ They are out of the match, and have again what they came with
function Gear.back(playerId)
    local kept = Config.FrameworkPlayer(playerId) and noteOf(playerId)
    if kept then
        local note, change, gone = Kits.release(Config.FrameworkArms(playerId), kept, Config.FrameworkUsedUp)
        Config.FrameworkArmsChange(playerId, change, note)
        vanished(playerId, nil, gone)
        later(playerId, function()
            note = noteOf(playerId)
            if note then
                restore(playerId, note)
            end
        end)
    else
        turns[playerId] = nil
    end
end

--@ They come to the server with a kit in their row. Their game does not know its weapons yet, so nothing has to wait
function Gear.load(playerId)
    local note = noteOf(playerId)
    if note then
        local change, gone = Kits.back(Config.FrameworkArms(playerId), note, Config.FrameworkUsedUp)
        Config.FrameworkArmsLoad(playerId, change)
        vanished(playerId, nil, gone)
    end
end

--@ Somebody gave a weapon of the kit away, or threw it away. As long as the note is there it stays with them
---@param target integer|nil
---@param ammo boolean only bullets for it, count of them
function Gear.moved(playerId, target, name, ammo, count)
    local note = noteOf(playerId)
    local own, lent = false, false
    if note then
        own, lent = Kits.holds(note, name)
    end
    if not own and not lent then
        return
    end
    if target and ammo then
        Config.FrameworkBullets(target, name, -count)
    elseif target then
        Config.FrameworkArmsChange(target, { take = { name } })
    end
    Config.FrameworkNotify(playerId, "kit_stays", "error")
    if ammo then
        return
    end
    local room = State.inside(playerId)
    if room and Gear.has(room, name) then
        fill(playerId, room, name)
    else
        --@ They are on their way out
        turns[playerId] = nil
        Config.FrameworkArmsChange(playerId, { give = { name } })
        restore(playerId, note)
    end
end

function Gear.leave(playerId)
    turns[playerId] = nil
end

--@ Says which weapons nobody will get
function Gear.check()
    for _, kit in ipairs(settings.kits) do
        for _, weapon in ipairs(kit.weapons) do
            if not Config.FrameworkKnows(weapon.name) then
                Console.warning("config", "the kit %s has the weapon %s, which the framework does not know. Nobody gets it", kit.name, weapon.name)
            end
        end
    end
end

--@ No thread runs any more
function Gear.stop()
    for _, playerId in ipairs(Config.FrameworkPlayers()) do
        local note = noteOf(playerId)
        if note then
            restore(playerId, note)
        end
    end
end

return Gear
