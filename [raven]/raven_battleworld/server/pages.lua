BattlePages = {}

--@ What the window asks for: history, rankings and people. One question of a player after the other, and only the newest that waits

local Pages, Book, Window, Archive, Ranking, Wire = BattlePages, BattleBook, BattleWindow, BattleArchive, BattleRanking, BattleWire

local features <const> = Book.features
local ranking <const> = features.ranking or {}

--@ { [playerId] = { next = question } } while one of theirs is answered
local asking = {}

local FIND <const> = {
    history = features.history and Archive.show,
    match = features.history and Archive.showMatch,
    gangs = ranking.gangs and Ranking.showGangs,
    players = ranking.players and Ranking.showPlayers,
    weapons = ranking.weapons and Ranking.showWeapons,
    weapon = ranking.weapons and Ranking.showWeapon,
    person = features.stats and Ranking.showPerson,
}

local function answer(playerId, question)
    local kind, number = question[1], question[2]
    local run = FIND[Wire.FINDS[kind]]
    local data, why = false, "off"
    if run then
        data, why = run(playerId, question[3], question[4], question[5])
    end
    if Window.isOpen(playerId) then
        TriggerClientEvent("raven_battleworld:found", playerId, kind, number, data or false)
        if not data and why then
            Config.FrameworkNotify(playerId, why, "error")
        end
    end
end

---@param kind integer of Wire.FIND
---@param number integer the page counts its questions, an answer to an old one is thrown away there
function Pages.find(playerId, kind, number, a, b, c)
    kind, number = math.tointeger(kind), math.tointeger(number)
    if not Wire.FINDS[kind or 0] or not number then
        return Config.FrameworkFlag(playerId, "asked for something that does not exist")
    elseif not Window.isOpen(playerId) then
        return
    end
    local question = { kind, number, a, b, c }
    if asking[playerId] then
        asking[playerId].next = question
        return
    end
    local mine = { next = question }
    asking[playerId] = mine
    while mine.next and asking[playerId] == mine do
        question, mine.next = mine.next, nil
        local ok, why = pcall(answer, playerId, question)
        if not ok then
            Console.error("window", "%s", tostring(why))
        end
    end
    if asking[playerId] == mine then
        asking[playerId] = nil
    end
end

function Pages.leave(playerId)
    asking[playerId] = nil
end

return Pages
