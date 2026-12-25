MarketOrder = {}

--@ The rules for a purchase with tickets on its way. The tickets are in the tables of the gang system, what is bought ends up in the
--@ row of the player or in the garage, and no single command writes both. So every purchase has a row and a number: an item, money or
--@ a weapon is saved together with the number in the row of the player, a vehicle has a plate that was written down before

local Order = MarketOrder

--@ Seconds in which nobody looks at a new purchase, the gang system can still be working on it
Order.QUIET = 30

function Order.ref(id)
    return ("market:%d"):format(id)
end

--@ What to do with a purchase nobody works on any more
---@param handed boolean|nil Whether the player or the garage has it, nil when nobody can say now
---@param here boolean|nil The player is on the server. Always true for a vehicle
---@param age integer seconds since it began, or since they left
---@param patience integer seconds in which the row of somebody who left can still be saved
---@return string "close" it is where it belongs, "back" the gang gets its tickets, "wait"
function Order.next(handed, here, age, patience)
    if handed == nil then
        return "wait"
    elseif handed then
        return "close"
    end
    return age >= (here and Order.QUIET or patience) and "back" or "wait"
end

return Order
