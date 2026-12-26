BattleSides = {}

--@ Who belongs to which side, and who belongs to the council

local Sides, Book, Rules, State = BattleSides, BattleBook, BattleRules, BattleState

local POLICE <const> = "raven_police"

local council <const> = type(Config.Council) == "table" and Config.Council or {}

local function usual(playerId)
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return false
    end
    local least = type(council.jobs) == "table" and tonumber(council.jobs[player.job])
    if least and player.grade >= least and player.duty then
        return true
    end
    for _, group in ipairs(type(council.groups) == "table" and council.groups or {}) do
        if group == player.group() then
            return true
        end
    end
    return council.admin ~= false and Config.FrameworkAdmin(playerId)
end

---@return boolean
function Sides.council(playerId)
    return RavenHooks.ask("IsCouncil", false, playerId, usual(playerId)) == true
end

--@ Who may do both: decide about a match and be part of it
---@return boolean
function Sides.above(playerId)
    return council.ownGang == true or Config.FrameworkAdmin(playerId)
end

--@ Whether the gang of somebody does not fight in a match with these terms. Admins never count as one of them
---@return boolean neutral, string|nil why
function Sides.neutral(playerId, terms)
    if terms.mode == Rules.MODE.open or Sides.above(playerId) then
        return true
    end
    local who = Config.Gang.of(playerId)
    if who.unknown then
        return false, "not_now"
    elseif who.gangs[terms.a] or terms.b and who.gangs[terms.b] then
        return false, "own_match"
    end
    return true
end

--@ May they decide about this match. Somebody who fights or fought in it, or whose gang does, may not. Admins may
---@return boolean may, string|nil why
function Sides.decides(playerId, room)
    if not Sides.council(playerId) then
        return false, "no_right"
    end
    local player = Config.FrameworkPlayer(playerId)
    --@ Before a match without points starts it hurts nobody
    if player and room.byWho[player.identifier] and (room.flow or room.terms.rank) and not Sides.above(playerId) then
        return false, "own_match"
    end
    return Sides.neutral(playerId, room.terms)
end

--@ Both sides of a new room, with their names as they are now
---@return table|nil sides, string|nil why
function Sides.make(terms)
    local colors = type(Config.Colors) == "table" and Config.Colors or {}
    local function plain(i, name)
        return { id = 0, name = name, tag = "", color = colors[i] }
    end
    if terms.mode == Rules.MODE.open then
        return { plain(1, Config.Locale.side_1), plain(2, Config.Locale.side_2) }
    end
    local a = Config.Gang.info(terms.a)
    local b = terms.mode == Rules.MODE.gangs and Config.Gang.info(terms.b) or nil
    if not a or terms.mode == Rules.MODE.gangs and not b then
        return nil, "no_gang"
    end
    return { a, b or plain(2, Config.Locale.side_citizens) }
end

--@ The side a player would be in now
---@param wish integer|nil
---@return integer|nil side, string|nil why
function Sides.of(playerId, terms, wish)
    local who = terms.mode == Rules.MODE.open and { gangs = {}, citizen = true } or Config.Gang.of(playerId)
    if who.unknown then
        return nil, "not_now"
    end
    return Rules.side(terms, who, wish)
end

--@ Whoever an officer holds does not get away into a match. Here and not in the hook, so it also counts with a hook file from before
---@return string|nil why
local function custody(playerId)
    if not Book.features.custody then
        return nil
    end
    local answered, held = Config.Call(POLICE, "isCuffed", playerId)
    if answered and held == true then
        return "is_cuffed"
    end
    --@ A raven_police from before 1.1.0 has no jail and does not answer
    answered, held = Config.Call(POLICE, "isJailed", playerId)
    return answered and held == true and "is_jailed" or nil
end

--@ Whether anything outside of the match keeps somebody out. Can take a moment
---@return boolean allowed, string|nil why
function Sides.allowed(room, playerId, side)
    local allowed, why = RavenHooks.allow("CanJoin", playerId, State.brief(room), side)
    if not allowed then
        return false, why
    end
    why = custody(playerId)
    return why == nil, why
end

--@ Whether somebody still belongs where they joined, asked again when it is their turn
---@return boolean|nil fits nil when nobody can say it right now
---@return string|nil why
function Sides.fits(room, playerId, side)
    local now, why = Sides.of(playerId, room.terms, side)
    if why == "not_now" then
        return nil, why
    elseif now ~= side then
        return false, why
    end
    local allowed
    allowed, why = Sides.allowed(room, playerId, side)
    if not allowed then
        return false, why
    elseif Config.FrameworkVitals(playerId) <= 0 then
        return false, "is_down"
    end
    return true
end

--@ Whether somebody leads the gang of their side
---@return boolean
function Sides.leads(playerId, room, side)
    local gang = room.sides[side].id
    return gang ~= 0 and Config.Gang.of(playerId).leads[gang] == true
end

--@ Everybody who is asked to join a room
---@return integer[]
function Sides.asked(terms, sides)
    local out, seen = {}, {}
    local function add(playerId)
        playerId = math.tointeger(tonumber(playerId))
        if playerId and not seen[playerId] then
            seen[playerId] = true
            out[#out + 1] = playerId
        end
    end
    for _, side in ipairs(sides) do
        if side.id > 0 then
            for _, playerId in ipairs(Config.Gang.online(side.id)) do
                add(playerId)
            end
        end
    end
    return out
end

--@ The same for people without a gang. Looks at everybody who is here, a few at a time
---@param run fun(playerId: integer)
function Sides.citizens(run)
    for i, playerId in ipairs(Config.FrameworkPlayers(true)) do
        if i % 50 == 0 then
            Wait(50)
        end
        if Config.FrameworkPlayer(playerId) and Config.Gang.of(playerId).citizen then
            run(playerId)
        end
    end
end

return Sides
