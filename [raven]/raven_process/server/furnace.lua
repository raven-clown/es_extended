ProcessOven = {}

--@ Furnaces. Filling and emptying are written down before anything moves, and the player carries a number in the same row as the bag
--@ (see shared/domain/marks.lua of raven_lib). Whatever goes wrong in between, the next time the owner looks both sides are read and the
--@ rest is done or taken back

local Oven, Rules, Furnace, Marks, Gate, Trade, Ledger = ProcessOven, ProcessRules, ProcessFurnace, RavenMarks, ProcessGate, ProcessTrade, ProcessLedger
local FASTER <const> = tonumber(Config.FasterMost) or 60
local SEED_MOST <const> = 2147483647

local locks = RavenLocks.new()
local last = nil

local wallet = RavenWallet.new({
    player = function(identifier)
        return Config.FrameworkPlayerOf(identifier)
    end,
    save = function(playerId)
        Config.FrameworkSave(playerId)
    end,
    saved = function(identifier)
        return Config.DatabaseMarks(identifier)
    end,
})

local function stamp()
    last = Marks.stamp(last, os.time())
    return last
end

--@ Until the highest number was read nobody can fill or empty anything
function Oven.start(from)
    last = from
end

local function because(code, name, count)
    if code == "missing" then
        return code, count, name
    end
    return code, name
end

--@ The player still has their number in memory. The row in the database has to say so as well before the furnace may go on
---@return boolean settled
local function settle(row, marks)
    local step = Furnace.next(row, marks)
    if step == "fine" then
        return true
    elseif step == "drop" then
        Config.DatabaseDrop(row.id)
        row.gone = true
        return true
    elseif step == "back" then
        Config.DatabaseBack(row.id, row.turn)
        row.state, row.turn, row.upto, row.ends = Furnace.BURNS, 0, 0, 0
        return true
    end
    local mark = step == "burn" and row.id or Marks.given(row.turn)
    if not wallet.saved(row.identifier, mark) then
        return false
    end
    if step == "burn" then
        Config.DatabaseBurn(row.id)
        row.state = Furnace.BURNS
    else
        Config.DatabaseClose(row.id, row.turn, row.ends == 1)
        row.gone, row.state, row.taken, row.turn, row.upto = row.ends == 1, Furnace.BURNS, row.upto, 0, 0
    end
    return true
end

--@ All furnaces of the player with everything that was left open brought to an end. Only inside of the lock
---@return table|nil rows nil while something is still on its way
local function read(player)
    local rows = Config.DatabaseFurnaces(player.identifier)
    local now = Config.FrameworkPlayer(player.source)
    if not now or now.identifier ~= player.identifier then
        return nil
    end
    local marks, clear = now.marks(), true
    local out = {}
    for _, row in ipairs(rows) do
        if not settle(row, marks) then
            clear = false
        elseif not row.gone then
            out[#out + 1] = row
        end
    end
    if not clear then
        return nil
    end
    --@ Every row is settled, so whatever number is left belongs to something that is long over
    if #marks > 0 then
        now = Config.FrameworkPlayer(player.source)
        if not now or now.identifier ~= player.identifier then
            return nil
        end
        now.mark({})
    end
    return out
end

local function find(rows, place, slot)
    for _, row in ipairs(rows) do
        if row.place == place.name and row.slot == slot then
            return row
        end
    end
end

--@ Who may stand here. With recipe also what it asks for
---@return table|nil player, string|nil why, any
local function visitor(playerId, place, point, recipe)
    local why = Gate.body(playerId, place) or Gate.at(playerId, point)
    if why then
        return nil, why
    end
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return nil, "refused"
    end
    local value
    why, value = Gate.rights(playerId, player, place, recipe)
    if why then
        return nil, why, value
    end
    return player
end

--@ The place, the point and the player have to be what they were before somebody waited for the database
local function again(playerId, identifier, place, point)
    local player, why = visitor(playerId, place, point)
    if player and player.identifier ~= identifier then
        return nil, "refused"
    end
    return player, why
end

--@ nil when it left the config or takes something else now. What went in goes back then
local function recipeOf(place, row)
    local recipe = place.byName[row.recipe]
    return recipe and Furnace.same(recipe, row.uses) and recipe or nil
end

local function view(rows, place)
    local out, now = {}, os.time()
    for _, row in ipairs(rows) do
        if row.place == place.name then
            local recipe = recipeOf(place, row)
            out[#out + 1] = { row.slot, recipe and recipe.index or 0, row.rounds, row.taken, row.duration, math.max(0, now - row.since) }
        end
    end
    return out
end

local function send(playerId, place, point, rows)
    TriggerClientEvent("raven_process:furnaces", playerId, place.index, point.index, view(rows, place))
end

local function describe(place, recipe, rounds, done)
    return { place = place.name, recipe = recipe, way = "furnace", rounds = rounds, done = done }
end

--@ One request of a player after the other. A second one while the first still runs is dropped, so the button twice is once
local function alone(playerId, act)
    local player = Config.FrameworkPlayer(playerId)
    if not player or not last then
        return false, "unavailable"
    end
    if locks.busy(player.identifier) then
        return false, "busy"
    end
    return locks.run({ player.identifier }, function()
        local ok, done, why, a, b = pcall(act, player)
        if not ok then
            Console.error("furnaces", "%s (id %s): %s", player.identifier, playerId, tostring(done))
            return false, "later"
        end
        return done, why, a, b
    end)
end

---@return boolean ok, string|nil why, any, any
function Oven.open(playerId, place, point)
    return alone(playerId, function()
        local player, why, value = visitor(playerId, place, point)
        if not player then
            return false, why, value
        end
        local rows = read(player)
        if not rows then
            return false, "later"
        end
        send(playerId, place, point, rows)
        return true
    end)
end

local function fill(player, playerId, place, point, slot, recipe, rounds)
    local who, why, value = visitor(playerId, place, point, recipe)
    if not who then
        return false, why, value
    end
    why = Gate.police(place)
    if why then
        return false, why
    end
    local level
    level, why, value = Gate.level(playerId, recipe)
    if why then
        return false, why, value
    end
    local allowed, refusal = Gate.hook("WillWork", { false, "unavailable" }, RavenHooks.allow, "WillWork", playerId, describe(place, recipe.name, rounds, 0))
    if not allowed then
        return false, refusal or "no_access"
    end
    local rows = read(player)
    if not rows then
        return false, "later"
    end
    if find(rows, place, slot) then
        send(playerId, place, point, rows)
        return false, "furnace_used"
    end

    who = Config.FrameworkPlayer(playerId)
    if not who or who.identifier ~= player.identifier then
        return false, "refused"
    end
    rounds = Rules.afford(recipe, who.count, rounds)
    if rounds < 1 then
        return false, because(Rules.missing(recipe, 1, who.count))
    end
    local boost = #recipe.boosts > 0 and Rules.boost(recipe, who.count) or nil
    local faster, extra = Rules.skill(recipe.skill, level)
    faster = faster + (boost and recipe.boosts[boost].faster or 0)
    faster = tonumber(Gate.hook("Faster", { faster }, RavenHooks.ask, "Faster", faster, playerId, describe(place, recipe.name, rounds, 0), faster)) or 0
    local id = stamp()
    local row = {
        id = id, state = Furnace.BEGUN, identifier = player.identifier, place = place.name, slot = slot, recipe = recipe.name, rounds = rounds, taken = 0,
        uses = Furnace.uses(recipe), duration = Rules.duration(recipe.duration, faster, FASTER), extra = math.floor(Rules.extra(extra)), seed = math.random(1, SEED_MOST),
        since = os.time(), turn = 0, upto = 0, ends = 0,
    }
    if not Config.DatabaseFill(row) then
        return false, "later"
    end

    who, why = again(playerId, player.identifier, place, point)
    local code, name, count
    if who then
        code, name, count = Rules.missing(recipe, rounds, who.count)
    end
    local own, gone = {}, {}
    if who and not code then
        local tools = { table.unpack(recipe.tools) }
        tools[#tools + 1] = boost and recipe.boosts[boost] or nil
        local broken = Rules.broken(tools, function()
            return math.random() * 100
        end)
        own = Rules.takes(recipe, rounds)
        for i = 1, #broken do
            local with = Rules.merge(own, { broken[i] })
            if #Rules.lacking(with, who.count) == 0 then
                own = with
                gone[#gone + 1] = broken[i].name
            end
        end
    end
    if not who or code or not Trade.run(who, own, {}, "Furnace " .. recipe.name, id) then
        Config.DatabaseDrop(id)
        if code then
            return false, because(code, name, count)
        end
        return false, why or "refused"
    end
    for i = 1, #gone do
        Config.FrameworkNotify(playerId, "broke", "info", gone[i])
    end
    --@ From here on the goods are in the furnace, whatever the answer says
    if not wallet.saved(player.identifier, id) then
        return false, "later"
    end
    Config.DatabaseBurn(id)
    row.state = Furnace.BURNS
    wallet.unmark(player.identifier, id)
    rows[#rows + 1] = row
    send(playerId, place, point, rows)
    if place.log then
        Config.FrameworkLog("Furnace filled", ("%s filled furnace %d at %s with %s, %d rounds"):format(Config.FrameworkName(playerId), slot, place.name, Trade.text(own), rounds), playerId,
            { place = place.name, recipe = recipe.name, rounds = rounds })
    end
    local work = describe(place, recipe.name, rounds, 0)
    TriggerEvent("raven_process:filled", playerId, work, slot)
    RavenHooks.run("Started", playerId, work)
    return true
end

---@return boolean ok, string|nil why, any, any
function Oven.fill(playerId, place, point, slot, recipe, rounds)
    return alone(playerId, function(player)
        return fill(player, playerId, place, point, slot, recipe, rounds)
    end)
end

--@ What comes out: finished rounds as many as fit, and with stop also what was not burnt yet. That has to fit as a whole
---@return integer|nil upto, table|string gives or why, string|nil name, boolean|nil ends, integer|nil made without what only goes back, string|nil lost, table[]|nil gone
local function contents(player, place, row, stop)
    local recipe, room = recipeOf(place, row), Trade.room(player)
    if not recipe then
        local back, gone = Trade.known(row.uses and Furnace.whole(row.uses, row.rounds - row.taken) or {})
        local why, name = Rules.fits({}, back, player.count, room)
        if why then
            return nil, why, name
        end
        return row.rounds, back, nil, true, 0, nil, gone
    end
    local ready = Furnace.ready(row, os.time())
    local rest = stop and ready < row.rounds and Furnace.rest(row.uses or {}, row.rounds, ready) or nil
    if not rest and ready <= row.taken then
        return nil, "not_ready"
    end
    local fit, gives, why, name = Furnace.out(recipe, row, ready, rest, player.count, room)
    if not fit then
        return nil, why, name
    end
    return row.taken + fit, gives, nil, rest ~= nil or row.taken + fit >= row.rounds, Rules.total(gives) - Rules.total(rest or {}), why
end

local function empty(player, playerId, place, point, slot, stop)
    local who, why, value = visitor(playerId, place, point)
    if not who then
        return false, why, value
    end
    local rows = read(player)
    if not rows then
        return false, "later"
    end
    local row = find(rows, place, slot)
    if not row then
        send(playerId, place, point, rows)
        return false, "furnace_empty"
    end
    who, why = again(playerId, player.identifier, place, point)
    if not who then
        return false, why
    end
    local upto, gives, name, ends, made, lost, gone = contents(who, place, row, stop)
    if not upto then
        return false, gives, name
    end
    local turn = stamp()
    if not Config.DatabaseOwe(row, turn, upto, ends) then
        return false, "later"
    end

    local recipe = recipeOf(place, row)
    who, why = again(playerId, player.identifier, place, point)
    local code
    if who then
        code, name = Rules.fits({}, gives, who.count, Trade.room(who))
    end
    if not who or code or not Trade.run(who, {}, gives, "Furnace " .. row.recipe, Marks.given(turn)) then
        Config.DatabaseBack(row.id, turn)
        return false, code or why or "refused", code and name or nil
    end
    local done = upto - row.taken
    if recipe then
        Ledger.count(playerId, player.identifier, place, made)
        if lost then
            Config.FrameworkNotify(playerId, "bonus_lost", "info", lost)
        end
        if recipe.skill and recipe.skill.xp and done > 0 then
            Config.FrameworkXp(playerId, recipe.skill.name, recipe.skill.xp * done)
        end
    else
        Config.FrameworkNotify(playerId, "gone_recipe", "info")
        if gone and #gone > 0 then
            Console.warning("furnaces", "%s got nothing for %s out of furnace %d at %s, the server has no such item any more", player.identifier, Trade.text(gone), slot, place.name)
        end
    end
    local work = describe(place, row.recipe, row.rounds, upto)
    if place.log then
        Config.FrameworkLog("Furnace emptied", ("%s took %s out of furnace %d at %s, %d of %d rounds"):format(Config.FrameworkName(playerId), Trade.text(gives), slot, place.name, upto, row.rounds),
            playerId, { place = place.name, recipe = row.recipe, rounds = done })
    end
    TriggerEvent("raven_process:emptied", playerId, work, slot, gives)
    RavenHooks.run("Made", playerId, work, gives)
    --@ They have it. When this can not be written now the next look at the furnace does it
    if not wallet.saved(player.identifier, Marks.given(turn)) then
        return false, "later"
    end
    Config.DatabaseClose(row.id, turn, ends)
    wallet.unmark(player.identifier, Marks.given(turn))
    row.taken, row.gone = upto, ends
    local left = {}
    for _, other in ipairs(rows) do
        if not other.gone then
            left[#left + 1] = other
        end
    end
    send(playerId, place, point, left)
    return true
end

--@ stop = true also takes out what is not done yet
---@return boolean ok, string|nil why, any, any
function Oven.empty(playerId, place, point, slot, stop)
    return alone(playerId, function(player)
        return empty(player, playerId, place, point, slot, stop)
    end)
end

--@ For scripts: what burns at a place. Waits for the database
---@return table|nil { { slot, recipe, rounds, taken, ready, seconds }, ... }
function Oven.list(playerId, place)
    local player = Config.FrameworkPlayer(playerId)
    if not player or not last then
        return nil
    end
    local ok, rows = pcall(Config.DatabaseFurnaces, player.identifier)
    if not ok then
        return nil
    end
    local out, now = {}, os.time()
    for _, row in ipairs(rows) do
        if row.place == place.name then
            out[#out + 1] = {
                slot = row.slot, recipe = row.recipe, rounds = row.rounds, taken = row.taken, ready = Furnace.ready(row, now),
                seconds = math.max(0, math.ceil(row.since + row.rounds * row.duration / 1000 - now)),
            }
        end
    end
    return out
end

return ProcessOven
