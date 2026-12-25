MarketHands = {}

--@ Moves money and things of a player in memory, all of it or nothing. What the player has before and after counts, whatever the
--@ framework answers. Nothing here waits, so a purchase is never half done when somebody else gets a turn

local Hands = MarketHands

---@return integer change
local function moved(player, thing, run)
    local before = player.count(thing)
    local ok, err = pcall(run)
    if not ok then
        Console.error("goods", "the framework could not change %s of %s: %s", thing.name, player.identifier, tostring(err))
    end
    return player.count(thing) - before
end

---@param thing table { kind, name, ammo }
---@return boolean done
function Hands.give(player, thing, count, reason)
    local got = moved(player, thing, function()
        player.hand(thing, count, reason)
    end)
    if got == count then
        return true
    end
    if got > 0 and moved(player, thing, function()
        player.unhand(thing, got, reason)
    end) ~= -got then
        Console.error("goods", "%d %s could not be taken back from %s", got, thing.name, player.identifier)
    end
    return false
end

---@param account string
function Hands.back(player, account, amount, reason)
    if moved(player, { kind = MarketGoods.MONEY, name = account }, function()
        player.give(account, amount, reason .. " (refund)")
    end) ~= amount then
        Console.error("money", "%d of %s could not be given back to %s", amount, account, player.identifier)
    end
end

---@param account string
---@return boolean done
function Hands.pay(player, account, amount, reason)
    local paid = -moved(player, { kind = MarketGoods.MONEY, name = account }, function()
        player.take(account, amount, reason)
    end)
    if paid == amount then
        return true
    end
    if paid > 0 then
        Hands.back(player, account, paid, reason)
    end
    return false
end

return Hands
