ProcessTrade = {}

--@ Takes and gives in one go. Nothing in here waits, so nobody can move anything in between, and when any part is refused everything
--@ goes back

local Trade, Rules, Marks = ProcessTrade, ProcessRules, RavenMarks
local items = {}

function Trade.items(list)
    items = list
end

--@ Splits what the server still has from what it does not know any more. Without a list of items nothing counts as gone
---@return table[] there, table[] gone
function Trade.known(things)
    local there, gone = {}, {}
    for i = 1, #things do
        local out = things[i].kind == "item" and next(items) and not items[things[i].name] and gone or there
        out[#out + 1] = things[i]
    end
    return there, gone
end

function Trade.room(player)
    local weight, most = player.weight()
    return { weight = weight, max = most, item = function(name)
        return items[name]
    end }
end

--@ A function of the framework that fails counts as refused
local function try(fn, ...)
    local ok, answer = pcall(fn, ...)
    if not ok then
        Console.error("trade", "%s", tostring(answer))
        return false
    end
    return answer == true
end

local function lost(player, thing)
    Console.error("trade", "%s x%d could not go back to %s (id %s)", thing.name, thing.count, player.identifier, player.source)
end

---@param player table of Config.FrameworkPlayer, read just before
---@param own table[] what the player pays
---@param gives table[] what they get
---@param mark integer|nil a number that is saved together with the bag
---@return boolean done
function Trade.run(player, own, gives, reason, mark)
    local before = mark and player.marks()
    if mark then
        player.mark(Marks.with(before, mark))
    end
    local taken, given, ok = {}, {}, true
    for i = 1, #own do
        ok = try(player.take, own[i], reason)
        if not ok then
            break
        end
        taken[i] = own[i]
    end
    for i = 1, ok and #gives or 0 do
        ok = try(player.give, gives[i], reason)
        if not ok then
            break
        end
        given[i] = gives[i]
    end
    if ok then
        return true
    end
    for i = 1, #given do
        if not try(player.take, given[i], reason .. " undone") then
            lost(player, given[i])
        end
    end
    for i = 1, #taken do
        if not try(player.give, taken[i], reason .. " undone", true) then
            lost(player, taken[i])
        end
    end
    if mark then
        player.mark(before)
    end
    return false
end

--@ How many of each thing of a recipe there are, in the order of recipe.outs. This is what travels
function Trade.counts(recipe, things)
    local by, out = {}, {}
    for i = 1, #things do
        by[things[i].kind .. ":" .. things[i].name] = things[i].count
    end
    for i, thing in ipairs(recipe.outs) do
        out[i] = by[thing.kind .. ":" .. thing.name] or 0
    end
    return out
end

function Trade.text(things)
    local out = {}
    for i = 1, #things do
        out[i] = ("%s x%d"):format(things[i].name, things[i].count)
    end
    return #out > 0 and table.concat(out, ", ") or "nothing"
end

Trade.merge = Rules.merge

return ProcessTrade
