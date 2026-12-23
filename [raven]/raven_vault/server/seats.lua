Seats = {}

--@ Who is using a vault right now: everyone who has it open, and everyone a script like raven_crafting uses it for.
--@ Someone who does both counts once, staff never do

local Seats = Seats

--@ held[storage id][playerId] = { [resource] = true }
local held = {}

---@param open table The open vaults of each player, Vault.sessions
---@return integer count Players besides this one
function Seats.others(id, open, playerId)
    local n = 0
    local using = held[id] or {}
    for other in pairs(using) do
        n = n + (other ~= playerId and 1 or 0)
    end
    for other, mine in pairs(open) do
        if other ~= playerId and not using[other] then
            for i = 1, #mine do
                if mine[i].id == id and not mine[i].admin then
                    n = n + 1
                    break
                end
            end
        end
    end
    return n
end

function Seats.hold(id, playerId, by)
    held[id] = held[id] or {}
    held[id][playerId] = held[id][playerId] or {}
    held[id][playerId][by] = true
end

local function let(id, playerId, by)
    local using = held[id]
    local scripts = using and using[playerId]
    if not scripts then
        return
    end
    scripts[by] = nil
    if not next(scripts) then
        using[playerId] = nil
    end
    if not next(using) then
        held[id] = nil
    end
end

Seats.release = let

function Seats.left(playerId)
    for id, using in pairs(held) do
        using[playerId] = nil
        if not next(using) then
            held[id] = nil
        end
    end
end

--@ A script that stops can not let go of what it held
function Seats.stopped(by)
    local gone = {}
    for id, using in pairs(held) do
        for playerId in pairs(using) do
            gone[#gone + 1] = { id, playerId }
        end
    end
    for _, seat in ipairs(gone) do
        let(seat[1], seat[2], by)
    end
end
