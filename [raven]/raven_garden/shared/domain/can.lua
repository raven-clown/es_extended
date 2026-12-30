GardenCan = {}

--@ A watering can with some water in it is an item of its own for every use that is left: tool_wateringcan is empty,
--@ tool_wateringcan_3 has water for three plants. So the water goes wherever the can goes, and two cans never mix

local Can, Check = GardenCan, GardenCheck

---@param raw any Config.Can
---@param say fun(text: string, ...)
---@return table { uses, vip, most, items = { [0] = empty, ... }, levels = { [item] = uses } }
function Can.read(raw, say)
    raw = type(raw) == "table" and raw or {}
    local empty, filled = raw.empty, raw.filled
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
        if name ~= "empty" and name ~= "filled" and name ~= "uses" and name ~= "vip" then
            say("does not know %s", tostring(name))
        end
    end
    local out = { uses = numbers.uses // 1, vip = numbers.vip // 1, items = { [0] = empty }, levels = { [empty] = 0 } }
    out.most = math.max(out.uses, out.vip)
    for uses = 1, out.most do
        local item = filled:format(uses)
        out.items[uses], out.levels[item] = item, uses
    end
    return out
end

--@ The can that waters next: the one with the least water, so they become empty one after the other. want is the one that was used
---@param held fun(item: string): integer
---@return integer|nil uses that are left in it
function Can.pour(can, held, want)
    if want and want > 0 and can.items[want] and held(can.items[want]) > 0 then
        return want
    end
    for uses = 1, can.most do
        if held(can.items[uses]) > 0 then
            return uses
        end
    end
end

--@ The can that is filled next: the emptiest
---@param full integer How much this player can fill in
---@return integer|nil uses, boolean has any can at all
function Can.fill(can, held, full, want)
    if want and want < full and can.items[want] and held(can.items[want]) > 0 then
        return want, true
    end
    local any = false
    for uses = 0, can.most do
        if held(can.items[uses]) > 0 then
            if uses < full then
                return uses, true
            end
            any = true
        end
    end
    return nil, any
end

return Can
