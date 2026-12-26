BattleNews = {}

--@ One line about a result for people who were not in the match

local News, Book, State = BattleNews, BattleBook, BattleState

local ALL <const> = 1

--@ The text and what fills it
---@return string key, ...
local function line(room, best)
    local a, b, score, winner = room.sides[1].name, room.sides[2].name, room.flow.score, room.flow.winner
    if winner == 0 then
        return "news_draw", a, b, score[1], score[2]
    elseif winner == 2 then
        a, b, score = b, a, { score[2], score[1] }
    end
    if best then
        return "news_best", a, b, score[1], score[2], best
    end
    return "news_won", a, b, score[1], score[2]
end

---@return integer[]
local function readers(room)
    if Book.settings.memory.announce == ALL then
        return Config.FrameworkPlayers(true)
    end
    local out, seen = {}, {}
    for _, side in ipairs(room.sides) do
        for _, playerId in ipairs(side.id > 0 and Config.Gang.online(side.id) or {}) do
            if not seen[playerId] then
                seen[playerId], out[#out + 1] = true, playerId
            end
        end
    end
    return out
end

--@ Whoever fights sees nothing of it, neither here nor in another match
---@param best string|nil name of the best player
function News.tell(room, best)
    if not Book.features.announce then
        return
    end
    local text = table.pack(line(room, best))
    CreateThread(function()
        for _, playerId in ipairs(readers(room)) do
            if not State.inside(playerId) then
                Config.FrameworkNotify(playerId, text[1], "info", table.unpack(text, 2, text.n))
            end
        end
    end)
end

return News
