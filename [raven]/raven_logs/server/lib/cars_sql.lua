local Sql = {}
LogCarSql = Sql

local COLUMNS <const> = { "id", "vid", "plate", "model", "model_name", "car_name", "action", "owner", "other", "prev", "by_src", "resource", "event", "reason", "price", "detail" }
local NULLABLE <const> = { model_name = true, car_name = true, owner = true, other = true, prev = true, event = true, reason = true, detail = true }
local ACTIONS <const> = {
    created = true, found = true, owner = true, rent = true, rent_end = true, rent_move = true,
    plate = true, model = true, name = true, impound = true, release = true, removed = true,
    pound_send = true, refused = true, expired = true, expiry = true, out = true, ["in"] = true, suspect = true,
}
local MOVES <const> = { out = true, ["in"] = true }
local MAIN_TABLE <const> = "raven_logs_vehicles"
local MOVES_TABLE <const> = "raven_logs_vehicle_moves"

Sql.ACTIONS = ACTIONS
Sql.MOVES = MOVES

local function build()
    local cols, marks = {}, {}
    for i = 1, #COLUMNS do
        cols[i] = "`" .. COLUMNS[i] .. "`"
        marks[i] = NULLABLE[COLUMNS[i]] and "NULLIF(?, '')" or "?"
    end
    return table.concat(cols, ", "), "(" .. table.concat(marks, ", ") .. ")"
end

local COLS, ROW = build()

Sql.COLUMNS = COLUMNS
Sql.SELECT = "SELECT " .. COLS .. " FROM `raven_logs_vehicles`"

local function text(v, n)
    if v == nil then
        return ""
    end
    return tostring(v):sub(1, n)
end

local function u32(v)
    local n = math.tointeger(tonumber(v))
    return n and (n & 0xFFFFFFFF) or 0
end

Sql.u32 = u32

function Sql.valid(r)
    return type(r) == "table" and ACTIONS[r.action] == true and math.tointeger(tonumber(r.vid)) ~= nil and type(r.plate) == "string" and r.plate ~= ""
end

function Sql.row(r)
    return {
        r.id,
        math.tointeger(tonumber(r.vid)) or 0,
        text(r.plate, 12),
        u32(r.model),
        text(r.modelName, 32),
        text(r.name, 50),
        text(r.action, 16),
        text(r.owner, 64),
        text(r.other, 64),
        text(r.prev, 64),
        math.tointeger(tonumber(r.by)) or 0,
        text(r.resource, 64),
        text(r.event, 64),
        text(r.reason, 128),
        math.tointeger(tonumber(r.price)) or 0,
        text(r.detail, 128),
    }
end

function Sql.insert(rows, tableName)
    local params, n, marks = {}, 0, {}
    for i = 1, #rows do
        local row = Sql.row(rows[i])
        for j = 1, #COLUMNS do
            params[n + j] = row[j]
        end
        n = n + #COLUMNS
        marks[i] = ROW
    end
    return "INSERT IGNORE INTO `" .. (tableName or MAIN_TABLE) .. "` (" .. COLS .. ") VALUES " .. table.concat(marks, ", "), params
end

---Garage take-outs and stores go to their own table, kept for fewer days, so they never crowd a car's story.
function Sql.writes(rows)
    local main, moves = {}, {}
    for i = 1, #rows do
        local list = MOVES[rows[i].action] and moves or main
        list[#list + 1] = rows[i]
    end
    local out = {}
    if #main > 0 then
        out[#out + 1] = { Sql.insert(main, MAIN_TABLE) }
    end
    if #moves > 0 then
        out[#out + 1] = { Sql.insert(moves, MOVES_TABLE) }
    end
    return out
end

function Sql.moves(vid, limit)
    return "SELECT " .. COLS .. " FROM `" .. MOVES_TABLE .. "` WHERE `vid` = ? ORDER BY `id` DESC LIMIT ?", { vid, limit }
end

function Sql.purgeMoves(floor)
    return "DELETE FROM `" .. MOVES_TABLE .. "` WHERE `id` < ? LIMIT 5000", { floor }
end

---@param f { plate?: string, identifiers?: string[], model?: integer, vid?: integer, from?: number, to?: number }
function Sql.find(f, floor)
    local parts, params = {}, {}
    local range, rangeParams = "", {}
    local from, to = tonumber(f.from), tonumber(f.to)
    if from then
        range = range .. " AND `id` >= ?"
        rangeParams[#rangeParams + 1] = floor(from)
    end
    if to then
        range = range .. " AND `id` < ?"
        rangeParams[#rangeParams + 1] = floor(to + 1)
    end
    local function part(where, ...)
        parts[#parts + 1] = "(SELECT `vid`, `id` FROM `raven_logs_vehicles` WHERE " .. where .. range .. " ORDER BY `id` DESC LIMIT 500)"
        for _, v in ipairs({ ... }) do
            params[#params + 1] = v
        end
        for i = 1, #rangeParams do
            params[#params + 1] = rangeParams[i]
        end
    end
    local vid = math.tointeger(tonumber(f.vid))
    if vid then
        part("`vid` = ?", vid)
    end
    if type(f.plate) == "string" and f.plate ~= "" then
        part("`plate` = ?", f.plate:upper():sub(1, 12))
    end
    if type(f.identifiers) == "table" and #f.identifiers > 0 then
        part("`owner` IN (?)", f.identifiers)
        part("`other` IN (?)", f.identifiers)
    end
    local model = math.tointeger(tonumber(f.model))
    if model then
        part("`model` = ?", u32(model))
    end
    if type(f.modelName) == "string" and f.modelName ~= "" then
        part("`model_name` = ?", f.modelName:sub(1, 32))
    end
    if type(f.name) == "string" and f.name ~= "" then
        part("`car_name` = ?", f.name:sub(1, 50))
    end
    if #parts == 0 then
        part("1 = 1")
    end
    return "SELECT `vid`, MAX(`id`) AS `last` FROM (" .. table.concat(parts, " UNION ALL ") .. ") `hits` GROUP BY `vid` ORDER BY `last` DESC LIMIT 50", params
end

function Sql.history(vids)
    return Sql.SELECT .. " WHERE `vid` IN (?) ORDER BY `id` LIMIT 2000", { vids }
end

function Sql.platesShared(plates, vid)
    return "SELECT `plate`, `vid`, MIN(`id`) AS `first`, MAX(`id`) AS `last` FROM `raven_logs_vehicles` WHERE `plate` IN (?) AND `vid` <> ? GROUP BY `plate`, `vid` LIMIT 50", { plates, vid }
end

local PAID <const> = { created = true, owner = true, rent = true, release = true, pound_send = true }

---Money moved by the same script, to or from the people in a vehicle event, within two seconds of it.
function Sql.payments(events, floor, timeOf)
    local clauses, params = {}, {}
    for _, e in ipairs(events) do
        if PAID[e.action] and e.resource and e.resource ~= "" then
            local who = {}
            if e.owner then who[#who + 1] = e.owner end
            if e.other then who[#who + 1] = e.other end
            if #who > 0 and #clauses < 50 then
                local t = timeOf(e.id)
                clauses[#clauses + 1] = "(`id` >= ? AND `id` < ? AND `resource` = ? AND `identifier` IN (?))"
                params[#params + 1] = floor(t - 2)
                params[#params + 1] = floor(t + 3)
                params[#params + 1] = e.resource
                params[#params + 1] = who
            end
        end
    end
    if #clauses == 0 then
        return nil
    end
    return "SELECT `id`, `identifier`, `char_name`, `name`, `delta`, `resource`, `move`, `peer` FROM `raven_logs_items` WHERE `kind` = 'account' AND (" .. table.concat(clauses, " OR ") .. ") ORDER BY `id` LIMIT 200", params
end

---A shell is reported again after each restart; keep the first report of each end time.
function Sql.fold(list)
    local out, seen = {}, {}
    for _, e in ipairs(list) do
        if e.action == "expired" then
            local key = e.prev or ""
            if not seen[key] then
                seen[key] = true
                out[#out + 1] = e
            end
        else
            out[#out + 1] = e
        end
    end
    return out
end

local HOLDS <const> = { created = true, found = true, owner = true }

---Story of one vehicle, oldest first, moves left out. Marks every event where the plate or the model differs from the one before.
function Sql.summarize(vid, list)
    local s = { vid = vid, events = #list, owners = 0, plates = {}, models = {}, flags = {} }
    local owners, plates, models, modelNames = {}, {}, {}, {}
    local lastPlate, lastModel
    for _, e in ipairs(list) do
        local m = tonumber(e.model) or 0
        if e.modelName and m ~= 0 then
            modelNames[m] = e.modelName
        end
    end
    for _, e in ipairs(list) do
        if HOLDS[e.action] and e.owner and not owners[e.owner] then
            owners[e.owner] = true
            s.owners = s.owners + 1
        end
        if HOLDS[e.action] then
            s.owner = e.owner
        elseif e.action == "removed" then
            s.flags.removed = true
        elseif e.action == "refused" then
            s.flags.refused = true
        elseif e.action == "suspect" then
            s.flags.suspect = true
        elseif e.action == "expired" then
            s.flags.expired = true
        elseif e.action == "expiry" then
            s.flags.expired = nil
        end
        if lastPlate and e.plate ~= lastPlate then
            e.plateChanged = lastPlate
            s.flags.plate = true
        end
        local model = tonumber(e.model) or 0
        if model ~= 0 then
            if lastModel and model ~= lastModel then
                e.modelChanged = lastModel
                s.flags.model = true
            end
            lastModel = model
            e.modelName = e.modelName or modelNames[model]
            if not models[model] then
                models[model] = true
                s.models[#s.models + 1] = model
            end
        end
        lastPlate = e.plate
        if not plates[e.plate] then
            plates[e.plate] = true
            s.plates[#s.plates + 1] = e.plate
        end
        s.name = e.name
    end
    local first, last = list[1], list[#list]
    s.plate, s.model = last.plate, lastModel or 0
    s.modelName = lastModel and modelNames[lastModel] or nil
    s.origin = { action = first.action, resource = first.resource, reason = first.reason, time = first.time, price = first.price }
    s.first, s.last, s.lastAction = first.time, last.time, last.action
    return s
end

function Sql.entry(r)
    return {
        id = r.id, vid = r.vid, plate = r.plate, model = r.model, modelName = r.model_name, name = r.car_name, action = r.action,
        owner = r.owner, other = r.other, prev = r.prev, by = r.by_src ~= 0 and r.by_src or nil,
        resource = r.resource ~= "" and r.resource or nil, event = r.event, reason = r.reason,
        price = r.price ~= 0 and r.price or nil, detail = r.detail,
    }
end

return Sql
