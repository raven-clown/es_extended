RewardHands = {}

--@ Puts things into the bag of a player in memory, all of them or none. What the player has before and after counts, whatever the
--@ framework answers. Nothing here waits, so the things and their mark are always saved together

local Hands = RewardHands

---@return integer change
local function moved(player, thing, run)
    local before = player.count(thing)
    local ok, err = pcall(run)
    if not ok then
        Console.error("rewards", "the framework could not change %s of %s: %s", thing.name, player.identifier, tostring(err))
    end
    return player.count(thing) - before
end

local function undo(player, thing, count, reason)
    if count > 0 and moved(player, thing, function()
        player.unhand(thing, count, reason)
    end) ~= -count then
        Console.error("rewards", "%d %s could not be taken back from %s", count, thing.name, player.identifier)
    end
end

---@param things table[] { { kind, name, count, ammo }, ... }
---@return boolean done false when not all of them arrived, then none did
function Hands.give(player, things, reason)
    for i, thing in ipairs(things) do
        local got = moved(player, thing, function()
            player.hand(thing, thing.count, reason)
        end)
        if got ~= thing.count then
            undo(player, thing, got, reason)
            for back = i - 1, 1, -1 do
                undo(player, things[back], things[back].count, reason)
            end
            return false
        end
    end
    return true
end

return Hands
