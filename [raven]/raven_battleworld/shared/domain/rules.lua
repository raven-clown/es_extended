BattleRules = {}

--@ What a room is agreed on, and who may be in which side of it

local Rules = BattleRules

Rules.MODE = { gangs = 1, citizens = 2, open = 3 }
Rules.MODES = { "gangs", "citizens", "open" }
--@ No limit
Rules.FREE = -1

local PASSWORD <const> = 24

local function within(value, range)
    value = math.tointeger(tonumber(value))
    return value and value >= range.least and value <= range.most and value or nil
end

local function flag(value, usual)
    if type(value) ~= "boolean" then
        return usual
    end
    return value
end

--@ { [place of a weapon] = most }, FREE for no limit, 0 when it is not allowed
---@param raw table|nil what a player sent: a list with one number for each weapon of the config
---@return integer[]|nil limits nil when somebody made it up
function Rules.limits(raw, settings)
    local out = {}
    for i, weapon in ipairs(settings.weapons.list) do
        out[i] = weapon.most or Rules.FREE
    end
    if raw == nil then
        return out
    end
    if type(raw) ~= "table" then
        return nil
    end
    for i in ipairs(out) do
        local value = raw[i]
        if value ~= nil then
            value = math.tointeger(tonumber(value))
            if not value or value < Rules.FREE or value > 30 then
                return nil
            end
            out[i] = value
        end
    end
    --@ A skin has the limit of its weapon
    for i in ipairs(out) do
        out[i] = out[settings.weapons.main(i)]
    end
    return out
end

---@param raw table what the page sent
---@return table|nil terms nil with the reason when it can not be
---@return string|nil why
function Rules.read(raw, settings, features)
    if type(raw) ~= "table" then
        return nil, "bad_room"
    end
    local room = settings.room
    local mode = math.tointeger(tonumber(raw.mode))
    local name = Rules.MODES[mode or 0]
    if not name or not features[name] then
        return nil, "no_mode"
    end
    local terms = { mode = mode }
    if mode ~= Rules.MODE.open then
        terms.a = math.tointeger(tonumber(raw.a))
        if not terms.a or terms.a < 1 then
            return nil, "pick_gang"
        end
        if mode == Rules.MODE.gangs then
            terms.b = math.tointeger(tonumber(raw.b))
            if not terms.b or terms.b < 1 then
                return nil, "pick_gang"
            elseif terms.a == terms.b then
                return nil, "same_gang"
            end
        end
    end
    terms.arena = math.tointeger(tonumber(raw.arena))
    if not terms.arena or not settings.arenas[terms.arena] then
        return nil, "no_arena"
    end
    for _, key in ipairs({ "size", "need", "time", "revives" }) do
        terms[key] = raw[key] == nil and room[key].usual or within(raw[key], room[key])
        if not terms[key] then
            return nil, "bad_room"
        end
    end
    for _, key in ipairs({ "field", "base", "final" }) do
        terms[key] = raw[key] == nil and settings.breaks[key] or within(raw[key], settings.breaks.limits)
        if not terms[key] then
            return nil, "bad_room"
        end
    end
    terms.revives = features.revive and terms.revives or 0
    terms.weapons = raw.weapons == nil and room.weapons or within(raw.weapons, { least = 1, most = #settings.kits > 0 and 3 or 2 })
    if terms.weapons == 3 then
        terms.kit = raw.kit == nil and 1 or within(raw.kit, { least = 1, most = #settings.kits })
        if not terms.kit then
            return nil, "bad_room"
        end
    end
    terms.locker = raw.locker == nil and room.locker or within(raw.locker, { least = 1, most = 4 })
    if not terms.weapons or not terms.locker then
        return nil, "bad_room"
    end
    if not features.locker or terms.kit then
        --@ Nothing of a kit goes into a vault
        terms.locker = 1
    elseif mode == Rules.MODE.open and terms.locker > 2 then
        --@ Nobody there stands for a gang
        terms.locker = 2
    end
    terms.auto, terms.call = flag(raw.auto, room.auto), features.call and mode ~= Rules.MODE.open and flag(raw.call, room.call) or false
    terms.friendly = features.friendly and flag(raw.friendly, room.friendly) or false
    terms.spectate = features.spectate and flag(raw.spectate, settings.spectate.usual) or false
    terms.story = features.story and settings.story and mode == Rules.MODE.gangs and flag(raw.story, true) or false

    local points = settings.points.modes[mode]
    terms.rank = features.points and settings.points.on and mode ~= Rules.MODE.open and flag(raw.rank, true) or false
    terms.win, terms.draw, terms.lose = points.win, points.draw, points.lose
    if settings.points.change then
        for _, key in ipairs({ "win", "draw", "lose" }) do
            if raw[key] ~= nil and raw[key] ~= points[key] then
                terms[key] = within(raw[key], { least = 0, most = settings.points.most })
                if not terms[key] then
                    return nil, "bad_room"
                end
            end
        end
    end

    terms.limits = Rules.limits(features.lock and raw.limits or nil, settings)
    if not terms.limits then
        return nil, "bad_room"
    end
    if not features.lock or terms.kit then
        for i in ipairs(terms.limits) do
            terms.limits[i] = Rules.FREE
        end
    end
    terms.put, terms.tell, terms.free = true, flag(raw.tell, settings.lock.tell), flag(raw.free, settings.lock.free)

    if raw.password ~= nil and raw.password ~= "" and mode == Rules.MODE.open and features.password then
        if type(raw.password) ~= "string" or #raw.password > PASSWORD then
            return nil, "bad_password"
        end
        terms.password = raw.password
    end
    return terms
end

local function place(list, value)
    for i, entry in ipairs(list) do
        if entry == value or type(entry) == "table" and entry.name == value then
            return i
        end
    end
    return value
end

--@ Names of a script or of the database become the numbers Rules.read takes
---@param options table mode, arena, weapons, kit as names or numbers, limits { [weapon name] = most }
---@return table
function Rules.raw(options, settings)
    local raw = {}
    for key, value in pairs(options) do
        raw[key] = value
    end
    raw.mode, raw.arena = place(Rules.MODES, raw.mode), place(settings.arenas, raw.arena)
    raw.weapons, raw.kit = place(BattleSettings.WEAPONS, raw.weapons), place(settings.kits, raw.kit)
    if type(raw.limits) == "table" then
        local limits = {}
        for i, weapon in ipairs(settings.weapons.list) do
            limits[i] = raw.limits[weapon.name]
        end
        raw.limits = limits
    end
    return raw
end

--@ The other way round, so another order in the config changes nothing that was written down
---@param terms table from Rules.read
---@return table options
function Rules.named(terms, settings)
    local out = {}
    for key, value in pairs(terms) do
        out[key] = value
    end
    out.mode, out.arena = Rules.MODES[terms.mode], settings.arenas[terms.arena].name
    out.weapons, out.kit = BattleSettings.WEAPONS[terms.weapons], terms.kit and settings.kits[terms.kit].name
    out.limits = {}
    for i, weapon in ipairs(settings.weapons.list) do
        out.limits[weapon.name] = terms.limits[i]
    end
    return out
end

--@ Whether a match is worth other points than the config says
function Rules.priced(terms, settings)
    local usual = settings.points.modes[terms.mode]
    return terms.rank and (terms.win ~= usual.win or terms.draw ~= usual.draw or terms.lose ~= usual.lose)
end

--@ Whether a weapon is allowed at all
function Rules.allowed(terms, settings, code)
    if terms.kit then
        return settings.kits[terms.kit].codes[code] == true
    end
    local limit = terms.limits[code]
    if limit == 0 then
        return false
    end
    return terms.weapons == 2 or settings.weapons.kind(code) == BattleWeapons.KIND.melee
end

--@ The side somebody belongs to
---@param who table { gangs = { [gang id] = true }, citizen = boolean }
---@param wish integer|nil the side they picked, only open rooms ask for it
---@return integer|nil side, string|nil why
function Rules.side(terms, who, wish)
    if terms.mode == Rules.MODE.gangs then
        if who.gangs[terms.a] then
            --@ A member of both picks
            return who.gangs[terms.b] and wish == 2 and 2 or 1
        elseif who.gangs[terms.b] then
            return 2
        end
        return nil, "only_gangs"
    elseif terms.mode == Rules.MODE.citizens then
        if who.gangs[terms.a] then
            return 1
        elseif who.citizen then
            return 2
        end
        return nil, "no_gang_only"
    end
    if wish == 1 or wish == 2 then
        return wish
    end
    return nil, "pick_side"
end

--@ People each side needs to start when the time is over
function Rules.enough(terms, share)
    return math.max(1, math.ceil(terms.size * share - 0.0001))
end

return Rules
