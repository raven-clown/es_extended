GameshopPrizes = {}

--@ Hands things to a player: as much as fits, the rest waits for them

local Prizes, Rules, Waiting = GameshopPrizes, GameshopRules, GameshopWaiting
Prizes.items = {}
--@ Deliveries that wait for a vehicle: { [job] = true }, job = { identifier, rest, todo, now }
local running = {}

--@ A framework function that fails counts as refused
local function try(fn, ...)
    local ok, answer, extra = pcall(fn, ...)
    if not ok then
        Console.error("prizes", "%s", tostring(answer))
        return false
    end
    return answer, extra
end

Prizes.try = try

function Prizes.room(player)
    local weight, most = player.weight()
    return { weight = weight, max = most, item = function(name)
        return Prizes.items[name]
    end }
end

---@param own table|nil What goes away for it
---@return string|nil code, string|nil name
function Prizes.full(player, things, own)
    local list = {}
    for i = 1, #things do
        if things[i].kind == "item" or things[i].kind == "weapon" then
            list[#list + 1] = things[i]
        end
    end
    return Rules.fits(own or {}, list, player.count, Prizes.room(player))
end

local function with(thing, count)
    local out = {}
    for key, value in pairs(thing) do
        out[key] = value
    end
    out.count = count
    return out
end

--@ How many of it fit in the bag
local function fitting(player, thing)
    if not Prizes.full(player, { thing }) then
        return thing.count
    end
    if thing.kind ~= "item" then
        return 0
    end
    local least, most = 0, thing.count
    while most - least > 1 do
        local middle = (least + most) // 2
        if Prizes.full(player, { with(thing, middle) }) then
            most = middle
        else
            least = middle
        end
    end
    return least
end

---@param over boolean|nil Past the weight and the limit
---@return table|nil rest What is left of it
local function give(player, thing, reason, over)
    if thing.kind == "vehicle" then
        local done = try(Config.GiveVehicle, player, thing)
        if done ~= true then
            Console.warning("prizes", "%s could not get the vehicle %s, it waits for them", player.identifier, thing.name)
            return thing
        end
        return nil
    end
    over = over and thing.kind == "item" and Prizes.items[thing.name] ~= nil
    local count = over and thing.count or fitting(player, thing)
    if count < 1 or not try(player.give, with(thing, count), reason, nil, over) then
        return thing
    end
    return count < thing.count and with(thing, thing.count - count) or nil
end

--@ Vehicles come last, they wait for the database and the player may be gone by then
---@param player table|nil nil when the player is gone, then all of it waits
---@param last boolean|nil The resource stops, there is no time for vehicles
---@param over boolean|nil Items come past the weight and the limit
---@return table waiting
function Prizes.deliver(player, identifier, things, reason, last, over)
    local rest, vehicles = {}, {}
    for i = 1, #things do
        local thing = things[i]
        if thing.kind == "vehicle" then
            vehicles[#vehicles + 1] = thing
        elseif player then
            rest[#rest + 1] = give(player, thing, reason, over)
        else
            rest[#rest + 1] = thing
        end
    end
    local job = { identifier = identifier, rest = rest, todo = vehicles }
    running[job] = true
    Waiting.hold(identifier)
    while #vehicles > 0 do
        job.now = table.remove(vehicles, 1)
        rest[#rest + 1] = (not player or last) and job.now or give(player, job.now, reason, over)
        job.now = nil
    end
    --@ Saving takes a moment. A stop in that moment would add the same things again if the job was still there
    local mine = running[job]
    running[job] = nil
    if #rest > 0 and mine then
        Waiting.add(identifier, rest, last)
    end
    Waiting.release(identifier)
    return rest
end

--@ The resource stops while a garage still works. What did not get its turn waits for the player, the one on its way is up to the garage
function Prizes.stop()
    for job in pairs(running) do
        running[job] = nil
        local rest = {}
        for _, list in ipairs({ job.rest, job.todo }) do
            for i = 1, #list do
                rest[#rest + 1] = list[i]
            end
        end
        if #rest > 0 then
            Waiting.add(job.identifier, rest, true)
        end
        if job.now then
            Console.warning("prizes", "the vehicle %s was on its way to %s when the resource stopped, look whether it arrived", job.now.name, job.identifier)
        end
    end
end

--@ Something the server does not know any more can never be taken, so it does not keep the player from opening the next box
function Prizes.blocking(list)
    local count = 0
    for i = 1, #list do
        if list[i].kind ~= "item" or Prizes.items[list[i].name] then
            count = count + 1
        end
    end
    return count
end

--@ Takes all of it or nothing
---@return boolean paid
function Prizes.pay(player, price, reason)
    for i = 1, #price do
        if not try(player.take, price[i], reason) then
            for k = 1, i - 1 do
                if not try(player.give, price[k], reason .. " undone", nil, true) then
                    Console.error("prizes", "%s x%d could not go back to %s", price[k].name, price[k].count, player.identifier)
                end
            end
            return false
        end
    end
    return true
end

function Prizes.describe(list)
    local out = {}
    for i = 1, #list do
        out[i] = list[i].count > 1 and ("%s x%d"):format(list[i].name, list[i].count) or list[i].name
    end
    return #out > 0 and table.concat(out, ", ") or "nothing"
end
