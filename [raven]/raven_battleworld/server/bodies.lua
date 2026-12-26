BattleBodies = {}

--@ Taking players out of the city and putting them back. Where they were is written down before anything else, so a crash brings them
--@ back as well

local Bodies, Book, Records, Arena = BattleBodies, BattleBook, BattleRecords, BattleArena

local settings <const> = Book.settings
--@ How near to their place somebody has to be seen, twice, and ms after which nobody waits for it any more
local NEAR <const>, HOME <const> = 40, 30000

--@ { [playerId] = saved place } of everybody who is away from it, and of those the server did not see back there yet
local away, homing = {}, {}
--@ { [identifier] = { busy } } places that are being deleted
local dropping = {}

---@return boolean
function Bodies.away(playerId)
    return away[playerId] ~= nil
end

local function forbid(playerId, on)
    Config.Hold.forbid(playerId, on)
    Config.Bag.forbid(playerId, on)
end

--@ Somebody else forgot it when their resource started again
function Bodies.again()
    for playerId in pairs(away) do
        forbid(playerId, true)
    end
end

local function forget(identifier, code)
    local mine = {}
    dropping[identifier] = mine
    CreateThread(function()
        for _ = 1, 20 do
            if dropping[identifier] ~= mine then
                return
            end
            mine.busy = true
            local done = Records.try("a place could not be deleted", Config.DatabaseOutside, identifier, code)
            mine.busy = false
            if done then
                break
            end
            Wait(5000)
        end
        if dropping[identifier] == mine then
            dropping[identifier] = nil
        end
    end)
end

local function put(playerId, identifier, row)
    homing[playerId] = row
    Config.FrameworkExempt(playerId, 8000, "movement")
    Config.Medic.revive(playerId, row.health, row)
    TriggerClientEvent("raven_battleworld:left", playerId, row.x, row.y, row.z, row.h, row.health, row.armour)
    Config.FrameworkMove(playerId, 0, row)
    CreateThread(function()
        local till, seen = GetGameTimer() + HOME, 0
        while homing[playerId] == row do
            local at = Config.FrameworkPlace(playerId)
            seen = at and Arena.flat(at, row) <= NEAR and seen + 1 or 0
            if seen >= 2 or GetGameTimer() >= till then
                homing[playerId] = nil
                return forget(identifier, row.code)
            end
            Wait(1000)
        end
    end)
end

--@ Takes people into the world of a match
---@param people table[] persons with an id
---@return boolean done false when the database did not take their places. Nobody was moved then
function Bodies.take(room, people)
    local rows, ready = {}, {}
    for _, person in ipairs(people) do
        --@ Somebody who is still on the way home has the place they go to, not the one they are seen at
        local from = person.id and homing[person.id]
        local at = from or person.id and Config.FrameworkPlace(person.id)
        if at then
            local health, armour = at.health, at.armour
            if not from then
                health, armour = Config.FrameworkVitals(person.id)
            end
            rows[#rows + 1] = {
                identifier = person.who, code = room.code, x = at.x, y = at.y, z = at.z, h = at.h, health = math.max(1, math.floor(health + 0.5)), armour = math.floor(armour + 0.5),
            }
            ready[#ready + 1] = { person = person, id = person.id, row = rows[#rows], from = from }
            homing[person.id] = nil
        end
    end
    for _, row in ipairs(rows) do
        local drop = dropping[row.identifier]
        dropping[row.identifier] = nil
        while drop and drop.busy do
            Wait(50)
        end
    end
    local written = Records.try("places could not be written", Config.DatabaseInside, rows)
    for _, entry in ipairs(ready) do
        local person, player = entry.person, Config.FrameworkPlayer(entry.id)
        local here = player ~= nil and player.identifier == person.who
        if written and here and person.id == entry.id then
            away[entry.id] = entry.row
            forbid(entry.id, true)
            person.here, person.waiting = true, false
        elseif not entry.from then
            --@ They left in the meantime, or the answer got lost
            forget(person.who, room.code)
        elseif here then
            put(entry.id, person.who, written and entry.row or entry.from)
        end
    end
    return written
end

--@ Puts somebody on a place of their base
---@param index integer the how-manieth of their side
function Bodies.toBase(room, person, index)
    local arena = settings.arenas[room.terms.arena]
    local x, y, z, h = Arena.spot(arena, person.side, (index - 1) % 30 + 1)
    local at = { x = x, y = y, z = z, h = h }
    person.placed = GetGameTimer()
    TriggerClientEvent("raven_battleworld:go", person.id, at.x, at.y, at.z, at.h)
    if Config.FrameworkWorld(person.id) ~= room.world then
        Config.FrameworkMove(person.id, room.world, at)
    else
        Config.FrameworkExempt(person.id, 8000, "movement")
    end
end

--@ Back to where they were
function Bodies.free(person)
    local playerId = person.id
    local row = playerId and away[playerId]
    if not row then
        return
    end
    away[playerId] = nil
    Config.Medic.mode(playerId, nil)
    if Config.FrameworkPlayer(playerId) then
        put(playerId, person.who, row)
    end
    forbid(playerId, false)
end

--@ They left the server. Their row stays for the next time
function Bodies.lose(playerId)
    homing[playerId] = nil
    if away[playerId] then
        away[playerId] = nil
        forbid(playerId, false)
    end
end

--@ Somebody who came to the server is still written down as away
---@param landed fun() waits until the framework has put them into the world, it would undo the way home
---@return boolean back
function Bodies.back(playerId, identifier, landed)
    local ok, row = Records.try("a place could not be read", Config.DatabaseInsideOf, identifier)
    if not ok or not row or away[playerId] or homing[playerId] or not Config.FrameworkPlayer(playerId) then
        return false
    end
    homing[playerId] = row
    landed()
    if homing[playerId] ~= row or not Config.FrameworkPlayer(playerId) then
        return false
    end
    put(playerId, identifier, row)
    return true
end

--@ The resource stops: no thread runs any more, and the rows bring everybody back who is left behind
function Bodies.stop()
    for playerId, row in pairs(away) do
        Config.FrameworkExempt(playerId, 8000, "movement")
        TriggerClientEvent("raven_battleworld:left", playerId, row.x, row.y, row.z, row.h, row.health, row.armour)
        Config.FrameworkMove(playerId, 0, row)
        away[playerId] = nil
    end
end

return Bodies
