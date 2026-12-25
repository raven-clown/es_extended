MedicMode = {}

--@ What another script puts on the screen of somebody who is down: its own buttons, its own places. A mode belongs to a player and stays
--@ from one death to the next until the script takes it away

local Mode = MedicMode

--@ The place in the list is what travels, only add new ones at the end
Mode.KINDS = { "respawn", "help", "leave", "custom" }
Mode.STYLES = { "ring", "battle" }
--@ The keys of the screen a button can have, by their names in Config.Keys
Mode.KEYS = { "respawn", "call", "leave", "vote", "gang", "move" }

local USUAL <const> = { respawn = "respawn", help = "call", leave = "leave", custom = "vote" }
local MOST <const>, TEXT <const>, TEAM <const> = 6, 60, 128
local FIELDS <const> = {
    name = true, label = true, style = true, ends = true, lives = true, actions = true, team = true, watch = true, killer = true, treat = true, save = true, record = true,
    expire = true, call = true,
}
local ACTION <const> = {
    id = true, kind = true, key = true, label = true, note = true, count = true, wait = true, hold = true, at = true, health = true, armour = true, fee = true, on = true,
}

local places = {}
for _, list in ipairs({ Mode.KINDS, Mode.STYLES, Mode.KEYS }) do
    places[list] = {}
    for i, name in ipairs(list) do
        places[list][name] = i
    end
end

local function number(value, least, most)
    value = tonumber(value)
    return value and value == value and value >= least and value <= most and value or nil
end

local function whole(value, least, most)
    return math.tointeger(number(value, least, most))
end

local function text(value)
    return type(value) == "string" and value ~= "" and #value <= TEXT * 4 and value or nil
end

--@ A vector or a table with x, y and z. w is the heading
---@return table|nil { x, y, z, w }
function Mode.place(value)
    local kind = type(value)
    if kind ~= "table" and kind ~= "vector3" and kind ~= "vector4" then
        return nil
    end
    local x, y, z = number(value.x, -20000, 20000), number(value.y, -20000, 20000), number(value.z, -2000, 5000)
    if not x or not y or not z then
        return nil
    end
    local w = kind ~= "vector3" and (value.w or kind == "table" and value.heading) or nil
    return { x = x + 0.0, y = y + 0.0, z = z + 0.0, w = (number(w, -720, 720) or 0) + 0.0 }
end

local function unknown(entry, known)
    for name in pairs(entry) do
        if not known[name] then
            return tostring(name)
        end
    end
end

---@return table|nil action, string|nil why
local function readAction(raw)
    if type(raw) ~= "table" then
        return nil, "an action has to be a table"
    end
    local strange = unknown(raw, ACTION)
    if strange then
        return nil, ("an action does not know %s"):format(strange)
    end
    local kind = places[Mode.KINDS][raw.kind]
    local id = type(raw.id) == "string" and raw.id ~= "" and #raw.id <= 40 and raw.id or nil
    if not id or not kind then
        return nil, "an action needs an id and a kind: respawn, help, leave or custom"
    end
    local out = { id = id, kind = raw.kind, key = raw.key or USUAL[raw.kind], label = text(raw.label), note = text(raw.note), on = raw.on ~= false }
    if not places[Mode.KEYS][out.key] then
        return nil, ("the action %s has a key the screen does not know"):format(id)
    end
    out.wait, out.hold = number(raw.wait or 0, 0, 3600), number(raw.hold or 0, 0, 10)
    if not out.wait or not out.hold then
        return nil, ("wait is 0 to 3600 seconds and hold 0 to 10, look at %s"):format(id)
    end
    if raw.at ~= nil then
        out.at = Mode.place(raw.at)
        if not out.at then
            return nil, ("at of %s is no place"):format(id)
        end
    end
    for _, field in ipairs({ "health", "armour" }) do
        if raw[field] ~= nil then
            out[field] = number(raw[field], field == "health" and 1 or 0, 100)
            if not out[field] then
                return nil, ("%s of %s is a percentage"):format(field, id)
            end
        end
    end
    if raw.fee ~= nil then
        out.fee = whole(raw.fee, 0, 100000000)
        if not out.fee then
            return nil, ("fee of %s has to be whole money"):format(id)
        end
    end
    if raw.count ~= nil then
        local have, need = nil, nil
        if type(raw.count) == "table" then
            have, need = whole(raw.count[1], 0, 9999), whole(raw.count[2], 0, 9999)
        end
        if not have or not need then
            return nil, ("count of %s is { have, need }"):format(id)
        end
        out.count = { have, need }
    end
    return out
end

--@ Reads what a script gave. Nothing in it is trusted to have the right shape
---@return table|nil mode, string|nil why
function Mode.read(raw)
    if type(raw) ~= "table" then
        return nil, "a mode has to be a table"
    end
    local strange = unknown(raw, FIELDS)
    if strange then
        return nil, ("a mode does not know %s"):format(strange)
    end
    if type(raw.name) ~= "string" or raw.name == "" or #raw.name > 40 then
        return nil, "a mode needs a name of 40 letters at most"
    end
    local style = raw.style or "ring"
    if not places[Mode.STYLES][style] then
        return nil, "style is ring or battle"
    end
    local out = {
        name = raw.name, label = text(raw.label) or raw.name, style = style, watch = raw.watch == true, killer = raw.killer == true, treat = raw.treat ~= false, save = raw.save ~= false,
        record = raw.record ~= false, expire = raw.expire == true, call = raw.call == true, actions = {}, byId = {}, team = {},
    }
    if raw.ends ~= nil then
        out.ends = whole(math.floor(number(raw.ends, 0, 86400) or -1), 0, 86400)
        if not out.ends then
            return nil, "ends is how many seconds are left, 86400 at most"
        end
    end
    if raw.lives ~= nil then
        out.lives = whole(raw.lives, 0, 9999)
        if not out.lives then
            return nil, "lives is a whole number"
        end
    end
    if raw.team ~= nil then
        if type(raw.team) ~= "table" or #raw.team > TEAM then
            return nil, ("team is a list of %d player ids at most"):format(TEAM)
        end
        for i, id in ipairs(raw.team) do
            out.team[i] = whole(id, 1, 65535)
            if not out.team[i] then
                return nil, "team is a list of player ids"
            end
        end
    end
    if raw.actions ~= nil and (type(raw.actions) ~= "table" or #raw.actions > MOST) then
        return nil, ("actions is a list of %d at most"):format(MOST)
    end
    local keys = {}
    for i, entry in ipairs(raw.actions or {}) do
        local action, why = readAction(entry)
        if not action then
            return nil, why
        elseif out.byId[action.id] then
            return nil, ("the action %s is there twice"):format(action.id)
        elseif keys[action.key] then
            return nil, ("the actions %s and %s have the same key"):format(keys[action.key], action.id)
        end
        keys[action.key], out.byId[action.id], out.actions[i] = action.id, action, action
    end
    return out
end

--@ Whether an action may run now
---@param used integer how often the player respawned in this mode
---@param down number seconds since they went down
---@return string|nil why a key of config.locale.lua when it may not
---@return number|nil early seconds that are missing
function Mode.refuses(mode, action, used, down)
    if not action.on then
        return "not_now"
    end
    if down < action.wait then
        return "too_early", action.wait - down
    end
    if action.kind == "respawn" and mode.lives and used >= mode.lives then
        return "no_lives"
    end
end

---@return integer|nil left nil without a limit
function Mode.lives(mode, used)
    return mode.lives and math.max(0, mode.lives - used) or nil
end

--@ What the screen gets, in numbers where there is a list for them
---@param used integer
---@param now integer os.time
function Mode.pack(mode, used, now)
    local actions = {}
    for i, action in ipairs(mode.actions) do
        actions[i] = {
            places[Mode.KINDS][action.kind], places[Mode.KEYS][action.key], action.wait, action.hold, action.label or false, action.note or false, action.count and action.count[1] or false,
            action.count and action.count[2] or false, action.on, (action.health or 0), (action.fee or 0), action.at ~= nil,
        }
    end
    return {
        mode.label, places[Mode.STYLES][mode.style], mode.till and math.max(0, mode.till - now) or false, Mode.lives(mode, used) or false, actions, mode.watch and #mode.team > 0, #mode.team > 0,
        mode.call,
    }
end

--@ The same on the client
function Mode.unpack(row)
    local actions = {}
    for i, entry in ipairs(row[5] or {}) do
        actions[i] = {
            kind = Mode.KINDS[entry[1]], key = Mode.KEYS[entry[2]], wait = entry[3], hold = entry[4], label = entry[5] or nil, note = entry[6] or nil,
            count = entry[7] and { entry[7], entry[8] } or nil, on = entry[9] ~= false, health = entry[10] ~= 0 and entry[10] or nil, fee = entry[11], place = entry[12] == true,
        }
    end
    return {
        label = row[1], style = Mode.STYLES[row[2]] or "ring", ends = row[3] or nil, lives = row[4] or nil, actions = actions, watch = row[6] == true, team = row[7] == true,
        call = row[8] == true,
    }
end

return Mode
