BattleExtra = {}

--@ Points and numbers other scripts add. They are kept apart from what a match gave, each line with the script that wrote it, and the same
--@ ref counts once

local Extra, Book, Records = BattleExtra, BattleBook, BattleRecords

local features <const>, settings <const> = Book.features, Book.settings.memory.extra
local POINTS <const> = "points"

--@ { { name, label, by }, ... } of the numbers scripts registered
local stats = {}

---@return table[] { name, label }
function Extra.stats()
    local out = {}
    for i, stat in ipairs(stats) do
        out[i] = { stat.name, stat.label }
    end
    return out
end

---@return boolean
function Extra.known(name)
    for _, stat in ipairs(stats) do
        if stat.name == name then
            return true
        end
    end
    return false
end

---@param name string letters, digits and _
---@param label string what players read
---@return boolean ok, string|nil why
function Extra.register(name, label, by)
    if not features.extra then
        return false, "off"
    elseif type(name) ~= "string" or not name:match("^[%w_]+$") or #name > 40 or BattleBoards.SORT[name] then
        return false, "bad_name"
    elseif type(label) ~= "string" or label == "" or not utf8.len(label) or utf8.len(label) > 40 then
        return false, "bad_label"
    end
    for _, stat in ipairs(stats) do
        if stat.name == name then
            if stat.by ~= by then
                return false, "taken"
            end
            stat.label = label
            return true
        end
    end
    if #stats >= settings.stats then
        return false, "full"
    end
    stats[#stats + 1] = { name = name, label = label, by = by }
    return true
end

--@ A script stopped. What it added stays, its number is shown again once it is back
function Extra.gone(by)
    for i = #stats, 1, -1 do
        if stats[i].by == by then
            table.remove(stats, i)
        end
    end
end

---@param player number|string server id or identifier
---@return string|nil identifier
function Extra.who(player)
    local id = math.tointeger(tonumber(player))
    if id then
        local live = Config.FrameworkPlayer(id)
        return live and live.identifier or nil
    end
    return type(player) == "string" and player ~= "" and #player <= 64 and utf8.len(player) and player or nil
end

local function read(amount, ref)
    amount = math.tointeger(tonumber(amount))
    if not amount or amount == 0 or math.abs(amount) > settings.most then
        return nil, "bad_amount"
    end
    if type(ref) == "number" then
        ref = tostring(ref)
    end
    if ref ~= nil and (type(ref) ~= "string" or ref == "" or #ref > 80 or not utf8.len(ref)) then
        return nil, "bad_ref"
    end
    return amount, nil, ref
end

---@param stat string|nil a registered number, nil for points
---@param amount integer below 0 takes away
---@param ref string|integer|nil a number of your own, the same one again for this player answers true and counts nothing
---@param by string the script
---@return boolean ok, string|nil why "counted" when that ref was there already
function Extra.add(stat, player, amount, reason, ref, by)
    if not features.extra then
        return false, "off"
    elseif not Book.ready then
        return false, "not_ready"
    elseif stat and not Extra.known(stat) then
        return false, "no_stat"
    end
    local identifier, why = Extra.who(player), nil
    if not identifier then
        return false, "no_player"
    end
    amount, why, ref = read(amount, ref)
    if not amount then
        return false, why
    end
    stat = stat or POINTS
    local function counted()
        local ok, there = Records.try("points of a script could not be read", Config.DatabaseCounted, stat, identifier, ref)
        return ok and there
    end
    if ref and counted() then
        return true, "counted"
    end
    local now = os.time()
    local ok = Records.try("points of a script could not be written", Config.DatabaseExtra, {
        stat = stat, identifier = identifier, amount = amount, reason = Records.cut(reason), ref = ref, by = by:sub(1, 60), at = now, days = BattleBoards.written(Book.day(now)),
    })
    --@ Somebody was faster with the same ref, or only the answer got lost
    if not ok and not (ref and counted()) then
        return false, "failed"
    end
    return true
end

--@ Points of a gang, they go to raven_gangsystem
---@return boolean ok, string|nil why
function Extra.gang(gangId, amount, reason, ref, by)
    if not features.extra then
        return false, "off"
    elseif not Config.Gang.here() then
        return false, "no_gang"
    end
    local why
    amount, why, ref = read(amount, ref)
    if not amount then
        return false, why
    end
    local done
    done, why = Config.Gang.points(gangId, amount, Book.settings.points.group, reason and tostring(reason) or nil, ref, by)
    if not done then
        return false, "failed"
    end
    return why == nil or why == "counted", why
end

return Extra
