GardenCan = {}

--@ How often a can still waters goes wherever the can goes, and two cans never mix. Two kinds of cans work next to each other:
--@ the item of Config.Can.item when raven_core counts its uses, and the names from before, where tool_wateringcan is empty and
--@ tool_wateringcan_3 has water for three plants

local Can, Check = GardenCan, GardenCheck

---@param raw any Config.Can
---@param say fun(text: string, ...)
---@return table { item, uses, vip, most, items = { [0] = empty, ... }, levels = { [item] = uses } }
function Can.read(raw, say)
    raw = type(raw) == "table" and raw or {}
    local item, empty, filled = raw.item, raw.empty, raw.filled
    if item == nil or item == false then
        item = nil
    elseif not Check.item(item) then
        say("item has to be the name of an item or false, tool_can is used")
        item = "tool_can"
    end
    if not Check.item(empty) then
        say("empty has to be the name of an item, tool_wateringcan is used")
        empty = "tool_wateringcan"
    end
    if type(filled) ~= "string" or not filled:find("^[%w_]*%%d[%w_]*$") then
        say("filled has to be the name of an item with %%d for the uses that are left, %s_%%d is used", empty)
        filled = empty .. "_%d"
    end
    local numbers = Check.numbers({ uses = raw.uses, vip = raw.vip }, { uses = { 5, 1, 50 }, vip = { 10, 1, 50 } }, say)
    for name in pairs(raw) do
        if name ~= "item" and name ~= "empty" and name ~= "filled" and name ~= "uses" and name ~= "vip" then
            say("does not know %s", tostring(name))
        end
    end
    local out = { item = item, uses = numbers.uses // 1, vip = numbers.vip // 1, items = { [0] = empty }, levels = { [empty] = 0 } }
    out.most = math.max(out.uses, out.vip)
    for uses = 1, out.most do
        local item = filled:format(uses)
        out.items[uses], out.levels[item] = item, uses
    end
    return out
end

--@ The cans in a bag by what is left in them. One that the core counts comes before one with an old name
---@param count fun(item: string): integer
---@param pieces table[]|nil { { name, left, max, count }, ... } the cans the core counts
---@return table<integer, table> bag { [uses] = { name, max } }, max is nil for an old name. bag.most is the highest number to look at
function Can.bag(can, count, pieces)
    local bag = { most = can.most }
    for uses = 0, can.most do
        if count(can.items[uses]) > 0 then
            bag[uses] = { name = can.items[uses] }
        end
    end
    for _, piece in ipairs(pieces or {}) do
        local before = bag[piece.left]
        if piece.count > 0 and not (before and before.max and before.max >= piece.max) then
            bag[piece.left] = { name = piece.name, max = piece.max }
            bag.most = math.max(bag.most, piece.left)
        end
    end
    return bag
end

--@ The can that waters next: the one with the least water, so they become empty one after the other. want is the one that was used
---@param bag table what Can.bag answered
---@return integer|nil uses that are left in it
function Can.pour(bag, want)
    if want and want > 0 and bag[want] then
        return want
    end
    for uses = 1, bag.most do
        if bag[uses] then
            return uses
        end
    end
end

--@ The can that is filled next: the emptiest
---@param full integer How much this player can fill in
---@return integer|nil uses, boolean has any can at all, integer|nil full what will be in it
function Can.fill(bag, full, want)
    local function room(uses)
        local most = bag[uses].max and math.min(full, bag[uses].max) or full
        return uses < most and most or nil
    end
    if want and bag[want] and room(want) then
        return want, true, room(want)
    end
    local any = false
    for uses = 0, bag.most do
        if bag[uses] then
            local most = room(uses)
            if most then
                return uses, true, most
            end
            any = true
        end
    end
    return nil, any
end

return Can
