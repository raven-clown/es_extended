--@ Lines in the server console with a category, a part and switches for each. Load it first in server_scripts: '@raven_core/console.lua'
--@ What is printed is set in config/console.lua of raven_core
local OWN <const> = GetCurrentResourceName()
local CORE <const> = "raven_core"
local CONVAR <const> = "raven_console"
local CATEGORIES <const> = { "cheat", "error", "warning", "start", "join", "save", "staff", "info" }
local COUNT_PROBLEMS_MS <const> = 15000
local MOST_WINDOWS <const> = 200

local began <const> = GetGameTimer()

local config = {}
local source <const> = LoadResourceFile(CORE, "config/console.lua")
local chunk, problem = load(source or "return {}", "@@raven_core/config/console.lua")
local loadedConfig, result = pcall(chunk or error, problem)

if loadedConfig and type(result) == "table" then
    config = result
else
    print(("^1config/console.lua of raven_core has an error, everything is printed: %s^7"):format(tostring(result)))
end

local Look <const> = config.Look or {}
local Accent <const> = config.Accent or "^5"
local Repeat <const> = config.Repeat or {}

Console = { categories = CATEGORIES, config = config }

--@ The switches

local isCategory = {}
for i = 1, #CATEGORIES do
    isCategory[CATEGORIES[i]] = true
end

---@param text string? "save=0 raven_logs:discord=1 only=raven_garage,cheat"
---@return table show, table? only nil when the text has none
function Console.parse(text)
    local show, only = {}, nil

    for key, value in (text or ""):gmatch("([^%s=]+)=(%S*)") do
        if key == "only" then
            only = {}
            for name in value:gmatch("[^,]+") do
                only[#only + 1] = name
            end
        elseif value == "0" or value == "1" then
            show[key] = value == "1"
        end
    end

    return show, only
end

local function setOf(list)
    local set = {}
    for i = 1, #(list or {}) do
        set[list[i]] = true
    end
    return next(set) and set or nil
end

local function mix(text)
    local show, only = Console.parse(text)
    local rules = { show = {}, only = setOf(only or config.Only) }

    for key, value in pairs(config.Show or {}) do
        rules.show[key] = value ~= false
    end
    for key, value in pairs(show) do
        rules.show[key] = value
    end

    return rules
end

local rulesText, rules

---@return table { show = { [name] = boolean }, only = { [name] = true }? } from the config and the live switches
function Console.rules()
    local text = GetConvar(CONVAR, "")
    if text ~= rulesText then
        rulesText, rules = text, mix(text)
    end
    return rules
end

---@param category string
---@param part string?
---@param resource string? this one when left out
---@return boolean
function Console.shows(category, part, resource)
    resource = resource or OWN
    local current = Console.rules()
    local show, only = current.show, current.only
    local ofPart, ofCategory = resource .. ":" .. (part or category), resource .. ":" .. category

    if category == "cheat" then
        if show[ofCategory] ~= nil then
            return show[ofCategory]
        end
        return show.cheat ~= false
    end

    local exact = show[ofPart]
    if exact == nil then
        exact = show[ofCategory]
    end

    if only then
        if only[ofPart] or only[ofCategory] or only[category] then
            return exact ~= false
        end
        if not only[resource] then
            return false
        end
    end

    if exact ~= nil then
        return exact
    end
    if show[resource] == false and not (only and only[resource]) then
        return false
    end
    return show[category] ~= false
end

--@ The text

local function clean(value)
    if type(value) == "table" then
        return tostring(value[1])
    end
    if type(value) ~= "string" then
        return value
    end
    return (value:gsub("%^+%d?", ""):gsub("[\r\n]+", "\n    "):gsub("[\0-\8\11-\31\127]", ""))
end

---@param text string for string.format, each value is shown in the accent color
---@return string
function Console.format(text, ...)
    local count = select("#", ...)
    if count == 0 then
        return text
    end

    local values = { ... }
    for i = 1, count do
        values[i] = clean(values[i])
        if values[i] == nil then
            values[i] = "nil"
        end
    end

    local ok, line = pcall(string.format, (text:gsub("%%[%-%d%.]*[sdf]", Accent .. "%0^7")), table.unpack(values, 1, count))
    if ok then
        return line
    end

    for i = 1, count do
        values[i] = tostring(values[i])
    end
    return ("%s (%s)"):format(text, table.concat(values, ", "))
end

---@param value number
---@return string "12,345"
function Console.digits(value)
    local text = ("%d"):format(math.floor(value))
    local head, tail = text:match("^(%-?%d%d?%d?)(.*)$")

    if #tail % 3 ~= 0 then
        local sign, digits = text:match("^(%-?)(%d+)$")
        local first = #digits % 3
        head, tail = sign .. digits:sub(1, first), digits:sub(first + 1)
    end

    return head .. tail:gsub("(%d%d%d)", ",%1")
end

---@param ms number
---@param kind "join" | "save" | "saveall" | "start"
---@return table a value for the lines below, green, yellow or red
function Console.time(ms, kind)
    local slow = (config.Slow or {})[kind] or {}
    local color = "^2"

    if slow[2] and ms >= slow[2] then
        color = "^1"
    elseif slow[1] and ms >= slow[1] then
        color = "^3"
    end

    return { ("%s%s ms"):format(color, Console.digits(ms)) }
end

---@return boolean true when a save of one player took so long that it is worth a warning
function Console.isSlow(ms, kind)
    local slow = (config.Slow or {})[kind] or {}
    return slow[2] ~= nil and ms >= slow[2]
end

local function put(category, part, owner, text)
    local look = Look[category] or {}
    local clock = config.Clock and os.date(config.Clock) .. " " or ""
    local from = owner and owner ~= OWN and ("^5[%s]^7 "):format(owner) or ""

    print(("^7%s%s%-6s^7%-10s %s%s^7"):format(clock, look.color or "^7", look.label or category:upper(), part or "", from, text))
end

local windows, windowCount = {}, 0

local function sweep(now)
    windowCount = 0
    for key, window in pairs(windows) do
        if now >= window.till and window.count <= Repeat.Lines then
            windows[key] = nil
        else
            windowCount = windowCount + 1
        end
    end
end

local limited <const> = setOf(Repeat.Categories)

local function heldBack(key, category, part, owner, text)
    local most, seconds = Repeat.Lines or 0, Repeat.Seconds or 10
    if most <= 0 or (limited and not limited[category]) then
        return false
    end

    local now = GetGameTimer()
    local window = windows[key]

    if not window or (now >= window.till and window.count <= most) then
        if windowCount >= MOST_WINDOWS then
            sweep(now)
        end
        if not window then
            windowCount = windowCount + 1
        end
        windows[key] = { till = now + seconds * 1000, count = 1 }
        return false
    end

    window.count = window.count + 1
    window.text = text

    if window.count == most + 1 then
        SetTimeout(math.max(window.till - now, 0), function()
            windows[key] = nil
            windowCount = windowCount - 1
            put(category, part, owner, Console.format("%s more like this in %s s, the last one: ", window.count - most, seconds) .. window.text)
        end)
    end

    return window.count > most
end

--@ The start report

local loaded, order = {}, {}
local problems = { error = 0, warning = 0 }
local doneAt = began
local reporting = false

local function report()
    if reporting then
        return
    end
    reporting = true

    SetTimeout(0, function()
        reporting = false
        local list = {}
        for i = 1, #order do
            list[i] = { loaded[order[i]], order[i] }
        end
        TriggerEvent("raven_core:console:loaded", OWN, {
            version = GetResourceMetadata(OWN, "version", 0) or "",
            began = began,
            ms = doneAt - began,
            loaded = list,
            errors = problems.error,
            warnings = problems.warning,
        })
    end)
end

---Tells the start table what was loaded. The time of the resource runs until the last call
---@param count number
---@param what string "garages"
function Console.loaded(count, what)
    if loaded[what] == nil then
        order[#order + 1] = what
    end
    loaded[what] = count
    doneAt = GetGameTimer()
    report()
end

report()

--@ The lines

---@param category string
---@param part string?
---@param owner string? the resource the line is about, this one when left out
---@param text string finished text
---@param key string? lines with the same key count as repeated, the text when left out
function Console.write(category, part, owner, text, key)
    if problems[category] and GetGameTimer() - began < COUNT_PROBLEMS_MS and (owner == nil or owner == OWN) then
        problems[category] = problems[category] + 1
        report()
    end

    if not Console.shows(category, part, owner) then
        return
    end

    key = table.concat({ category, part or "", owner or "", key or text }, "\31")
    if heldBack(key, category, part, owner, text) then
        return
    end

    put(category, part, owner, text)
end

--@ Console.error("save", "could not save %s: %s", name, err), the same for every category but start
for i = 1, #CATEGORIES do
    local category = CATEGORIES[i]

    Console[category] = function(part, text, ...)
        --@ Each cheat line counts for itself, so one player cannot hide another
        Console.write(category, part, nil, Console.format(text, ...), category ~= "cheat" and text or nil)
    end
end

---A line of a table, without a part and never counted as repeated
---@param category string
---@param text string
function Console.row(category, text)
    put(category, nil, nil, text)
end

---The answer to a command typed in the console, always printed
---@param text string
function Console.reply(text, ...)
    print(Console.format(text, ...) .. "^7")
end

---@param name string
---@return boolean
function Console.isCategory(name)
    return isCategory[name] == true
end
