RavenMenuSettings = {}

--@ Reads the config once, says what is wrong with it and falls back to what the resource comes with

local Settings = RavenMenuSettings

Settings.KINDS = { "default", "dialog", "list" }
Settings.KEYS = { "up", "down", "left", "right", "enter", "back" }

local PLACES <const> = {
    ["top-left"] = "top-left", ["top"] = "top", ["top-right"] = "top-right",
    ["left"] = "left", ["center"] = "center", ["right"] = "right",
    ["bottom-left"] = "bottom-left", ["bottom"] = "bottom", ["bottom-right"] = "bottom-right",
    --@ Other words for the same places
    ["top-center"] = "top", ["bottom-center"] = "bottom", ["middle"] = "center",
    ["middle-left"] = "left", ["middle-right"] = "right", ["center-left"] = "left", ["center-right"] = "right",
}

local function between(least, most, whole)
    return function(value)
        return type(value) == "number" and value >= least and value <= most and (not whole or value % 1 == 0)
    end
end

local function yes(value)
    return type(value) == "boolean"
end

local MS <const> = "has to be a number of ms from 10 to 10000"
--@ { what it is without a word in the config, what is allowed, what to say otherwise }
local FEATURES <const> = {
    default = {}, dialog = {}, list = {}, wrap = {}, colors = {}, counter = {}, hints = {}, sounds = {},
    hold = {
        delay = { 320, between(10, 10000), MS },
        every = { 90, between(10, 10000), MS },
        fast = { 40, between(10, 10000), MS },
        fastAfter = { 1400, between(10, 10000), MS },
    },
    numbers = {
        round = { true, yes, "has to be true or false" },
        positive = { true, yes, "has to be true or false" },
    },
}

local function set(...)
    local out = {}
    for _, name in ipairs({ ... }) do
        out[name] = true
    end
    return out
end

local KNOWN <const> = set("Features", "Position", "ForcePosition", "Scale", "Motion", "Margin", "Width", "Rows", "Letters", "Keys", "Menus", "Sounds", "Locale", "Hooks", "EventRoute")
local SOUNDS <const> = set("move", "turn", "enter", "back", "refuse")

---@param value any
---@return string|nil
function Settings.place(value)
    return type(value) == "string" and PLACES[value:lower():gsub("_", "-")] or nil
end

local function readFeature(name, options, value, say)
    if value ~= nil and type(value) ~= "boolean" and type(value) ~= "table" then
        say("Config.Features.%s has to be true, false or a table, it is turned on", name)
        value = true
    end
    if value == false then
        return false
    end
    local out, given = {}, type(value) == "table" and value or {}
    for option, rule in pairs(options) do
        local mine = given[option]
        if mine ~= nil and not rule[2](mine) then
            say("Config.Features.%s.%s %s", name, option, rule[3])
            mine = nil
        end
        if mine == nil then
            mine = rule[1]
        end
        out[option] = mine
    end
    for option in pairs(given) do
        if not options[option] then
            say("Config.Features.%s does not know %s", name, tostring(option))
        end
    end
    return out
end

local function readFeatures(raw, say)
    if raw ~= nil and type(raw) ~= "table" then
        say("Config.Features has to be a table")
        raw = nil
    end
    raw = raw or {}
    local out = {}
    for name, options in pairs(FEATURES) do
        out[name] = readFeature(name, options, raw[name], say)
    end
    for name in pairs(raw) do
        if not FEATURES[name] then
            say("Config.Features does not know %s", tostring(name))
        end
    end
    return out
end

local function unknown(where, given, known, say)
    for name in pairs(given) do
        if not known[name] then
            say("%s does not know %s", where, tostring(name))
        end
    end
end

local function checkSounds(sounds, say)
    unknown("Config.Sounds", sounds, SOUNDS, say)
    for name, sound in pairs(sounds) do
        local whole = type(sound) == "table" and type(sound.name) == "string" and type(sound.set) == "string"
        if SOUNDS[name] and sound ~= false and type(sound) ~= "string" and not whole then
            say("Config.Sounds.%s has to be { name = \"...\", set = \"...\" }, the name of a sound of raven_notify, or false", name)
        end
    end
end

---@param raw table|nil The Config
---@param say? fun(text: string, ...: any)
---@return table
function Settings.read(raw, say)
    raw = type(raw) == "table" and raw or {}
    say = say or function() end

    local function number(value, name, fallback, least, most, whole)
        if value == nil then
            return fallback
        end
        if between(least, most, whole)(value) then
            return value
        end
        say("%s has to be a %snumber from %s to %s, %s", name, whole and "whole " or "", least, most, fallback and fallback .. " is used" or "it is left out")
        return fallback
    end

    local function section(name)
        local value = raw[name]
        if value ~= nil and type(value) ~= "table" then
            say("Config.%s has to be a table", name)
            value = nil
        end
        return value or {}
    end

    for name, value in pairs(raw) do
        if not KNOWN[name] and type(value) ~= "function" then
            say("Config does not know %s", tostring(name))
        end
    end

    local out = { features = readFeatures(raw.Features, say) }

    out.position = Settings.place(raw.Position)
    if not out.position then
        if raw.Position ~= nil then
            say("Config.Position does not know %s, top-left is used", tostring(raw.Position))
        end
        out.position = "top-left"
    end
    if raw.ForcePosition ~= nil and not yes(raw.ForcePosition) then
        say("Config.ForcePosition has to be true or false, false is used")
    end
    out.force = raw.ForcePosition == true
    out.scale = number(raw.Scale, "Config.Scale", 1.0, 0.5, 2.0)
    out.motion = number(raw.Motion, "Config.Motion", 1.0, 0.0, 3.0)

    local margin = section("Margin")
    out.margin = {
        x = number(margin.x, "Config.Margin.x", 44, 0, 2000),
        y = number(margin.y, "Config.Margin.y", 44, 0, 1000),
        places = {},
    }
    for name, value in pairs(margin) do
        if name ~= "x" and name ~= "y" then
            local place = Settings.place(name)
            if not place or type(value) ~= "table" then
                say("Config.Margin does not know %s", tostring(name))
            else
                out.margin.places[place] = {
                    x = number(value.x, ("Config.Margin[\"%s\"].x"):format(name), out.margin.x, 0, 2000),
                    y = number(value.y, ("Config.Margin[\"%s\"].y"):format(name), out.margin.y, 0, 1000),
                }
            end
        end
    end

    local width, rows, letters = section("Width"), section("Rows"), section("Letters")
    out.width = {
        default = number(width.default, "Config.Width.default", 430, 240, 1200),
        dialog = number(width.dialog, "Config.Width.dialog", 520, 280, 1200),
        list = number(width.list, "Config.Width.list", 1240, 400, 1800),
    }
    out.rows = {
        default = number(rows.default, "Config.Rows.default", 10, 1, 20, true),
        list = number(rows.list, "Config.Rows.list", 10, 1, 20, true),
    }
    out.letters = {
        line = number(letters.line, "Config.Letters.line", 1000, 1, 100000, true),
        big = number(letters.big, "Config.Letters.big", 10000, 1, 100000, true),
    }

    unknown("Config.Width", width, out.width, say)
    unknown("Config.Rows", rows, out.rows, say)
    unknown("Config.Letters", letters, out.letters, say)
    if raw.Sounds ~= false then
        checkSounds(section("Sounds"), say)
    end

    local keys = section("Keys")
    unknown("Config.Keys", keys, set(table.unpack(Settings.KEYS)), say)
    out.keys = {}
    for i = 1, #Settings.KEYS do
        local name = Settings.KEYS[i]
        local key = keys[name]
        if key ~= nil and key ~= false and (type(key) ~= "string" or key == "") then
            say("Config.Keys.%s has to be the name of a key or false", name)
            key = false
        end
        out.keys[name] = key or false
    end

    out.menus = {}
    for name, value in pairs(section("Menus")) do
        if type(name) ~= "string" or type(value) ~= "table" then
            say("Config.Menus[\"%s\"] has to be a table", tostring(name))
        else
            local where = ("Config.Menus[\"%s\"]"):format(name)
            local place = Settings.place(value.align)
            if value.align ~= nil and not place then
                say("%s.align does not know %s", where, tostring(value.align))
            end
            for option in pairs(value) do
                if option ~= "align" and option ~= "rows" and option ~= "width" and option ~= "title" then
                    say("%s does not know %s", where, tostring(option))
                end
            end
            out.menus[name] = {
                align = place,
                rows = number(value.rows, where .. ".rows", nil, 1, 20, true),
                width = number(value.width, where .. ".width", nil, 240, 1800),
                title = value.title ~= nil and tostring(value.title) or nil,
            }
        end
    end
    return out
end

--@ How one menu looks: what the config says about it, then what the script asked for, then what is set for all
---@return table { align, rows, width, title }
function Settings.look(settings, kind, namespace, name, data)
    local whole = settings.menus[tostring(namespace)] or {}
    local mine = settings.menus[("%s/%s"):format(namespace, name)] or {}
    local asked = kind == "default" and not settings.force and Settings.place(data.align) or nil
    return {
        align = mine.align or whole.align or asked or kind == "default" and settings.position or "center",
        rows = mine.rows or whole.rows or settings.rows[kind],
        width = mine.width or whole.width or settings.width[kind],
        title = mine.title or whole.title or data.title,
    }
end

return Settings
