GardenStaff = {}

--@ What staff do with plants. What they take away stays in the database for a while and can be put back

local Staff, Store, Moves, Near, Clock = GardenStaff, GardenStore, GardenMoves, GardenNear, GardenClock
local settings <const>, features <const> = GardenSetup.settings, GardenSetup.features
local DAY <const>, CLOSE <const>, MOST <const>, LATEST <const> = 86400, 5.0, 2000, 5000

---@return table|nil
function Staff.nearest(coords, radius)
    return (Store.grid.nearest(coords.x, coords.y, coords.z, radius, function(plant)
        return not plant.hidden
    end))
end

--@ Takes plants away. by is who did it
---@param list table[]
---@return integer removed
function Staff.remove(list, by)
    local ready, rows = {}, {}
    for _, plant in ipairs(list) do
        if #ready < MOST and Moves.free(plant) and Store.plants[plant.id] == plant then
            plant.hold = true
            Store.settle(plant)
            ready[#ready + 1] = plant
            rows[#rows + 1] = { id = plant.id, at = plant.at, grown = plant.grown, water = plant.water }
        end
    end
    local done = 0
    for first = 1, #rows, settings.save.batch do
        local part = table.move(rows, first, math.min(#rows, first + settings.save.batch - 1), 1, {})
        local ok, err = pcall(Config.DatabaseRemove, part, os.time(), tostring(by or ""):sub(1, 64))
        if not ok then
            Console.error("database", "%d plants could not be removed: %s", #part, tostring(err))
        end
        for i = first, first + #part - 1 do
            local plant = ready[i]
            plant.hold = nil
            if ok then
                local view = Store.view(plant)
                Store.remove(plant)
                Near.gone(plant)
                TriggerEvent("raven_garden:removed", view, by)
                RavenHooks.run("Removed", view, by)
                done = done + 1
            end
        end
    end
    return done
end

---@return table|nil plant of a row of the database, nil for a kind the config does not have
function Staff.fromRow(row)
    local kind = settings.kindOf[row.kind]
    return kind and Store.dress({
        id = row.id, kind = kind, food = settings.foodOf[row.food] or 0, owner = row.owner, name = row.name, x = row.x, y = row.y, z = row.z,
        heading = row.heading, born = row.born, at = row.at, grown = row.grown, water = row.water,
    }) or nil
end

--@ Puts plants back that fit the question, the last removed ones first
---@param fits fun(row: table): boolean
---@return integer restored
function Staff.restore(fits)
    local done, now = 0, Clock.now()
    for _, row in ipairs(Config.DatabaseGone(LATEST)) do
        local plant = not Store.plants[row.id] and fits(row) and Staff.fromRow(row)
        if plant and Config.DatabaseRestore(row.id, now) and not Store.plants[row.id] then
            plant.at = now
            Store.add(plant)
            Near.tell(plant)
            done = done + 1
        end
    end
    return done
end

--@ Deletes for good what was removed long ago
function Staff.clean()
    local keep = tonumber(type(Config.Staff) == "table" and Config.Staff.keep) or 7
    repeat
        local gone = Config.DatabaseClean(os.time() - math.max(0, keep) * DAY)
    until gone < 1000
end

local function tell(playerId, key, kind, ...)
    Config.FrameworkNotify(playerId, key, kind or "info", ...)
end

local parts = {}

function parts.look(playerId, coords, value)
    if value then
        local player = Config.FrameworkPlayer(value)
        if not player then
            return tell(playerId, "staff_none", "error")
        end
        return tell(playerId, "staff_count", "info", player.name, Store.countOf(player.identifier))
    end
    local plant = Staff.nearest(coords, CLOSE)
    if not plant then
        return tell(playerId, "no_plant", "error")
    end
    local view = Store.view(plant)
    tell(playerId, "staff_look", "info", view.label, view.id, view.name, view.owner, view.percent, view.water // 60)
end

local function radiusOf(value)
    return math.min(value or CLOSE, tonumber(Config.Staff.most) or 100.0)
end

function parts.remove(playerId, coords, value)
    local list = {}
    if value then
        Store.grid.near(coords.x, coords.y, coords.z, radiusOf(value), function(plant)
            list[#list + 1] = plant
        end)
    else
        list[1] = Staff.nearest(coords, CLOSE)
    end
    if #list == 0 then
        return tell(playerId, "no_plant", "error")
    end
    local done = Staff.remove(list, playerId)
    tell(playerId, "staff_removed", "success", done)
    Config.FrameworkLog("Removed", ("%d plants around %.1f, %.1f"):format(done, coords.x, coords.y), playerId, nil, { count = done })
end

function parts.restore(playerId, coords, value)
    local radius = radiusOf(value)
    local done = Staff.restore(function(row)
        return GardenSetup.gap(row, coords) <= radius
    end)
    if done == 0 then
        return tell(playerId, "staff_none", "error")
    end
    tell(playerId, "staff_restored", "success", done)
    Config.FrameworkLog("Restored", ("%d plants around %.1f, %.1f"):format(done, coords.x, coords.y), playerId, nil, { count = done })
end

local busy = {}

function Staff.command(playerId, args)
    local part, value = parts[args[1]], tonumber(args[2])
    if value and (value ~= value or value <= 0) then
        value = nil
    end
    if not part then
        return tell(playerId, "staff_usage", "info", Config.Staff.command)
    elseif not Config.FrameworkCan(playerId, args[1]) then
        return tell(playerId, "no_right", "error")
    elseif not GardenWork.ready or busy[playerId] then
        return tell(playerId, "starting", "error")
    end
    local coords = GardenSetup.where(playerId)
    if not coords then
        return
    end
    busy[playerId] = true
    local ok, err = pcall(part, playerId, coords, value)
    busy[playerId] = nil
    if not ok then
        Console.error("staff", "%s of %s: %s", args[1], GetPlayerName(playerId), tostring(err))
        tell(playerId, "failed", "error")
    end
end

if features.staff and type(Config.Staff) == "table" and type(Config.Staff.command) == "string" and Config.Staff.command ~= "" then
    RegisterCommand(Config.Staff.command, function(playerId, args)
        if playerId == 0 then
            return Console.reply("Only in the game")
        end
        CreateThread(function()
            Staff.command(playerId, args)
        end)
    end, false)
end

return Staff
