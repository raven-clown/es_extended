GardenMoves = {}

--@ Steps that move an item and change a plant: planting, harvesting and fertilising. The bag is in the row of the player and the plant
--@ in a row of its own, and no single command writes both. So the row of the plant says first what is about to happen and who does it.
--@ Then the item moves, and in the same moment the player gets a mark that is saved together with their bag. A step without its mark in
--@ the saved row never happened: the seed is still in the bag, the harvest is still on the plant. With it the step is closed for good.
--@ That is looked at a little later for all steps of a player at once, so ten seeds cost one save

local Moves, Store, Near, Clock, M = GardenMoves, GardenStore, GardenNear, GardenClock, RavenMarks
local settings <const> = GardenSetup.settings

Moves.PLANT, Moves.HARVEST, Moves.FEED = 1, 2, 3
local PLANT <const>, HARVEST <const>, FEED <const> = 1, 2, 3
--@ Seconds in which the row of somebody who left can still be saved
local PATIENCE <const> = 60

local locks <const> = RavenLocks.new()
--@ { [id of the plant] = { plant, op, identifier, mark, before, food, since } }. before is how far the plant was without the fertiliser
local open = {}

---@return integer
function Moves.mark(id, op)
    return id * 4 + op
end

---@return integer
function Moves.count()
    local count = 0
    for _ in pairs(open) do
        count = count + 1
    end
    return count
end

--@ Marks of steps that are over are only in the way
local function clean(player)
    local marks, kept = player.marks(), {}
    for _, mark in ipairs(marks) do
        local step = open[mark // 4]
        if step and step.mark == mark then
            kept[#kept + 1] = mark
        end
    end
    if #kept < #marks then
        player.mark(kept)
    end
    return kept
end

Moves.clean = clean

--@ Moves items and sets the mark, without waiting in between. What the bag has afterwards counts, not what the framework answers
---@param things table[] { item, count }, below zero takes
---@return boolean moved
local function move(player, things, mark, reason)
    local marks = clean(player)
    player.mark(M.with(marks, mark))
    for i, thing in ipairs(things) do
        local before = player.count(thing.item)
        local run = thing.count < 0 and player.take or player.give
        local ok, err = pcall(run, thing.item, math.abs(thing.count), reason)
        if not ok then
            Console.error("items", "%s of %s could not be moved: %s", thing.item, player.identifier, tostring(err))
        end
        local moved = player.count(thing.item) - before
        if moved ~= thing.count then
            for back = i, 1, -1 do
                local amount = back == i and moved or things[back].count
                if amount ~= 0 then
                    pcall(amount > 0 and player.take or player.give, things[back].item, math.abs(amount), reason .. " undone", true)
                end
            end
            player.mark(marks)
            return false
        end
    end
    return true
end

local function remember(plant, op, identifier, fields)
    local step = fields or {}
    step.plant, step.op, step.identifier, step.mark = plant, op, identifier, Moves.mark(plant.id, op)
    plant.pending = step
    open[plant.id] = step
    return step
end

local function failed(what, plant, err)
    Console.error("database", "%s of plant %d: %s", what, plant.id, tostring(err))
end

--@ Puts a plant into the ground for a seed. The spot is taken from the first moment on
---@return boolean planted
---@return string|nil why
function Moves.plant(playerId, player, plant, seed)
    plant.hidden, plant.hold = true, true
    Store.add(plant)
    local ok, written = pcall(Config.DatabaseInsert, {
        id = plant.id, kind = settings.kinds[plant.kind].name, owner = plant.owner, name = plant.name, x = GardenWire.centimetres(plant.x),
        y = GardenWire.centimetres(plant.y), z = GardenWire.centimetres(plant.z), heading = plant.heading, born = plant.born, at = plant.at,
        grown = plant.grown, water = plant.water, food = "",
    }, PLANT, player.identifier)
    if not ok or not written then
        --@ It may be there after all. Without a mark it is deleted at the next look
        failed("planting", plant, written)
        Store.remove(plant)
        remember(plant, PLANT, player.identifier)
        return false, "failed"
    end
    local now = Config.FrameworkPlayer(playerId)
    if not now or now.identifier ~= player.identifier or now.count(seed) < 1 or not move(now, { { item = seed, count = -1 } }, Moves.mark(plant.id, PLANT), "Garden: planted") then
        Store.remove(plant)
        remember(plant, PLANT, player.identifier)
        return false, now and "no_seed" or "failed"
    end
    remember(plant, PLANT, player.identifier)
    plant.hidden, plant.hold = nil, nil
    Store.changed(plant, false)
    Near.tell(plant)
    return true
end

--@ Begins a step with a plant that stands. From here on nobody else gets to it
---@return boolean begun
---@return string|nil why
local function begin(plant, op, identifier, arg)
    if Store.plants[plant.id] ~= plant then
        return false, "gone"
    elseif plant.hold or plant.pending then
        return false, "wait"
    end
    plant.hold = true
    Store.settle(plant)
    local ok, begun = pcall(Config.DatabaseBegin, plant.id, op, identifier, arg, plant.at, plant.grown, plant.water)
    if ok and begun then
        return true
    end
    failed("a step", plant, ok and "its row is not free" or begun)
    --@ Nothing moved, so without a mark the next look opens the row again
    remember(plant, op, identifier)
    plant.hold = nil
    return false, "failed"
end

local function giveUp(plant, op, identifier)
    remember(plant, op, identifier)
    plant.hold = nil
    CreateThread(function()
        Moves.settle(identifier)
    end)
end

--@ Takes the plant and gives the things, once
---@param things table[] { item, count }
---@return boolean harvested
---@return string|nil why
function Moves.harvest(playerId, player, plant, things)
    local identifier = player.identifier
    local begun, why = begin(plant, HARVEST, identifier, "")
    if not begun then
        return false, why
    end
    local now = Config.FrameworkPlayer(playerId)
    if not now or now.identifier ~= identifier then
        giveUp(plant, HARVEST, identifier)
        return false, "failed"
    elseif not now.fits(things) or not move(now, things, Moves.mark(plant.id, HARVEST), "Garden: harvested") then
        giveUp(plant, HARVEST, identifier)
        return false, "no_space"
    end
    Store.remove(plant)
    remember(plant, HARVEST, identifier)
    plant.hold = nil
    Near.gone(plant)
    return true
end

---@param food table of settings.foods
---@return boolean fertilised
---@return string|nil why
function Moves.feed(playerId, player, plant, food)
    local identifier = player.identifier
    local begun, why = begin(plant, FEED, identifier, food.item)
    if not begun then
        return false, why
    end
    local now = Config.FrameworkPlayer(playerId)
    if not now or now.identifier ~= identifier or now.count(food.item) < 1
        or not move(now, { { item = food.item, count = -1 } }, Moves.mark(plant.id, FEED), "Garden: fertilised") then
        giveUp(plant, FEED, identifier)
        return false, now and "no_food" or "failed"
    end
    remember(plant, FEED, identifier, { food = food.item, before = { plant.at, plant.grown, plant.water } })
    plant.food = food.index
    Store.dress(plant)
    plant.hold = nil
    Store.changed(plant, false)
    Near.tell(plant)
    return true
end

local function over(step)
    open[step.plant.id] = nil
    step.plant.pending = nil
end

--@ The mark is saved: the step happened
local function close(step)
    local plant = step.plant
    if step.op == HARVEST then
        Config.DatabaseDelete(plant.id)
    elseif step.op == FEED then
        Config.DatabaseClose(plant.id, step.food)
        local food = settings.foodOf[step.food]
        if food and not plant.unknown and plant.food ~= food then
            plant.food = food
            Store.dress(plant)
        end
    else
        Config.DatabaseClose(plant.id)
    end
    over(step)
end

--@ The mark is not there and never will be: the step did not happen
local function undo(step)
    local plant = step.plant
    if step.op == PLANT then
        Config.DatabaseDelete(plant.id)
        if Store.plants[plant.id] == plant then
            Store.remove(plant)
            Near.gone(plant)
        end
        return over(step)
    end
    Config.DatabaseClose(plant.id)
    over(step)
    if step.op == FEED and step.before then
        plant.at, plant.grown, plant.water = table.unpack(step.before)
        plant.food = 0
        Store.dress(plant)
        Store.changed(plant)
        Near.tell(plant)
    elseif step.op == HARVEST and not plant.unknown and Store.plants[plant.id] ~= plant then
        Store.add(plant)
        Near.tell(plant)
    end
end

--@ player is the one who is here or nil, saved what their row says
local function decide(step, player, saved)
    if M.has(saved, step.mark) then
        return close(step)
    elseif player then
        --@ The mark is on them but was not saved, their next save has it
        if M.has(player.marks(), step.mark) then
            return
        end
        return undo(step)
    end
    step.since = step.since or os.time()
    if os.time() - step.since >= PATIENCE then
        undo(step)
    end
end

local function stepsOf(identifier)
    local out = {}
    for _, step in pairs(open) do
        if step.identifier == identifier then
            out[#out + 1] = step
        end
    end
    return out
end

--@ Saves the player if they are here, reads their row and closes what it proves
function Moves.settle(identifier)
    locks.run({ identifier }, function()
        local steps = stepsOf(identifier)
        if #steps == 0 or Config.FrameworkLeaving(identifier) then
            return
        end
        local player = Config.FrameworkPlayerOf(identifier)
        if player then
            Config.FrameworkSave(player.source)
        end
        local ok, saved = pcall(Config.DatabaseMarks, { identifier })
        if not ok then
            return Console.each("error", "database", "steps of %s stay open until the database answers: %s", identifier, tostring(saved))
        end
        --@ They can have left or come meanwhile
        player = Config.FrameworkPlayerOf(identifier)
        if not player and Config.FrameworkLeaving(identifier) then
            return
        end
        for _, step in ipairs(steps) do
            if open[step.plant.id] == step then
                local done, err = pcall(decide, step, player, saved[identifier] or {})
                if not done then
                    failed("closing a step", step.plant, err)
                end
            end
        end
        player = Config.FrameworkPlayerOf(identifier)
        if player then
            clean(player)
        end
    end)
end

--@ A plant with an open step takes no other one. Closes it now, so nobody has to wait for the next look
---@return boolean free
function Moves.free(plant)
    if plant.pending then
        Moves.settle(plant.pending.identifier)
    end
    return not plant.pending and not plant.hold
end

function Moves.all()
    local who = {}
    for _, step in pairs(open) do
        who[step.identifier] = true
    end
    for identifier in pairs(who) do
        local ok, err = pcall(Moves.settle, identifier)
        if not ok then
            Console.each("error", "database", "steps of %s stay open: %s", identifier, tostring(err))
        end
    end
end

function Moves.empty()
    open = {}
end

--@ A step the last run left behind
function Moves.found(plant, row)
    remember(plant, row.op, row.mover, { food = row.op == FEED and row.arg or nil })
end

--@ Closes everything the last run left behind, before anybody gets to a plant
function Moves.recover()
    local away = {}
    for _, step in pairs(open) do
        local identifier = step.identifier
        if not away[identifier] and not Config.FrameworkPlayerOf(identifier) and not Config.FrameworkLeaving(identifier) then
            away[identifier] = true
            away[#away + 1] = identifier
        end
    end
    for first = 1, #away, 100 do
        local part = table.move(away, first, math.min(#away, first + 99), 1, {})
        local saved = Config.DatabaseMarks(part)
        for _, identifier in ipairs(part) do
            for _, step in ipairs(stepsOf(identifier)) do
                step.since = 0
                decide(step, nil, saved[identifier] or {})
            end
        end
    end
    Moves.all()
end

return Moves
