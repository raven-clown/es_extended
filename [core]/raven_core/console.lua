--@ Lines in the server console with a category, a part and switches for each. Load it first in server_scripts: '@raven_core/console.lua'
--@ What is printed is set in config/console.lua of raven_core
local OWN <const> = GetCurrentResourceName()
local CORE <const> = "raven_core"
local CONVAR <const> = "raven_console"
local CATEGORIES <const> = { "cheat", "error", "warning", "start", "join", "save", "staff", "info" }
local COUNT_PROBLEMS_MS <const> = 15000
local MOST_WINDOWS <const> = 200

local began <const> = GetGameTimer()

local given = {}
local source <const> = LoadResourceFile(CORE, "config/console.lua")
local chunk, problem = load(source or "return {}", "@@raven_core/config/console.lua")
local loadedConfig, result = pcall(chunk or error, problem)

if loadedConfig and type(result) == "table" then
    given = result
elseif OWN == CORE then
    print(("^1config/console.lua of raven_core has an error, everything is printed: %s^7"):format(tostring(result)))
end

--@ A line is printed in the middle of a save or a ban, so a wrong setting must never raise an error there.
--@ It is told once and the default takes its place
local wrong = {}

local function pick(name, value, kind, default, fits)
    if value == nil then
        return default
    end
    if type(value) == kind and (not fits or fits(value)) then
        return value
    end
    wrong[#wrong + 1] = name
    return default
end

local function group(name)
    return pick(name, given[name], "table", {})
end

local function listOf(name, value, kind)
    local list = {}
    for i, entry in ipairs(pick(name, value, "table", {})) do
        list[#list + 1] = pick(("%s[%d]"):format(name, i), entry, kind)
    end
    return list
end

local function isColor(value)
    return value:match("^%^%d$") ~= nil
end

local function isPositive(value)
    return value > 0 and value < math.huge
end

local config <const> = {
    Show = {},
    Only = listOf("Only", given.Only, "string"),
    Secret = listOf("Secret", given.Secret, "string"),
    Look = {},
    Accent = pick("Accent", given.Accent, "string", "^5", isColor),
    Slow = {},
    Start = {},
    Clock = given.Clock ~= false and pick("Clock", given.Clock, "string", "%H:%M:%S", function(value)
        return (pcall(os.date, value))
    end),
    Command = given.Command ~= false and pick("Command", given.Command, "string", "console", function(value)
        return value:match("^[%w_%-]+$") ~= nil
    end),
}

for name, value in pairs(group("Show")) do
    config.Show[tostring(name)] = pick(("Show.%s"):format(tostring(name)), value, "boolean")
end
for category, look in pairs(group("Look")) do
    local name = ("Look.%s"):format(tostring(category))
    look = pick(name, look, "table", {})
    config.Look[category] = {
        label = pick(name .. ".label", look.label, "string"),
        color = pick(name .. ".color", look.color, "string", nil, isColor),
    }
end
for kind, times in pairs(group("Slow")) do
    config.Slow[kind] = listOf(("Slow.%s"):format(tostring(kind)), times, "number")
end

local start <const> = group("Start")
config.Start.Quiet = pick("Start.Quiet", start.Quiet, "number", 3, isPositive)
config.Start.Longest = pick("Start.Longest", start.Longest, "number", 60, isPositive)
config.Start.Mark = pick("Start.Mark", start.Mark, "boolean", true)
config.Start.Name = pick("Start.Name", start.Name, "string", "raven core")

local updates <const> = group("Updates")
config.Updates = {
    Check = pick("Updates.Check", updates.Check, "boolean", true),
    Url = pick("Updates.Url", updates.Url, "string", "https://github.com/raven-clown/es_extended/releases/latest/download/versions.json", function(value)
        return value:match("^https?://") ~= nil
    end),
    Wait = pick("Updates.Wait", updates.Wait, "number", 5, isPositive),
    Page = pick("Updates.Page", updates.Page, "string", "github.com/raven-clown/es_extended/releases"),
}

local repeats <const> = group("Repeat")
config.Repeat = {
    Lines = pick("Repeat.Lines", repeats.Lines, "number", 20),
    Seconds = pick("Repeat.Seconds", repeats.Seconds, "number", 10, isPositive),
    Categories = listOf("Repeat.Categories", repeats.Categories, "string"),
}

if #wrong > 0 and OWN == CORE then
    print(("^3config/console.lua of raven_core: these are not what they should be and the default is used: %s^7"):format(table.concat(wrong, ", ")))
end

local Look <const> = config.Look
local Accent <const> = config.Accent
local Repeat <const> = config.Repeat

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
    for i = 1, #list do
        set[list[i]] = true
    end
    return next(set) and set or nil
end

local function mix(text)
    local show, only = Console.parse(text)
    local rules = { show = {}, only = setOf(only or config.Only) }

    for key, value in pairs(config.Show) do
        rules.show[key] = value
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
    --@ "raven_core:save" means the save category, so a part with the name of a category has no switch of its own
    if isCategory[part] then
        part = nil
    end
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
    return (value:gsub("%^+%d?", ""):gsub("%c+", " "))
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
    if type(value) ~= "number" or value ~= value or math.abs(value) >= 2 ^ 53 then
        return tostring(value)
    end

    local text =("%d"):format(math.floor(value))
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
    local slow = config.Slow[kind] or {}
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
    local slow = config.Slow[kind] or {}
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
    local most, seconds = Repeat.Lines, Repeat.Seconds
    --@ A list of wrong settings is read as a whole, each line of it names another one
    if most <= 0 or part == "config" or (limited and not limited[category]) then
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
    count, what = tonumber(count) or 0, tostring(what)
    if loaded[what] == nil then
        order[#order + 1] = what
    end
    loaded[what] = count
    doneAt = GetGameTimer()
    report()
end

report()

--@ raven_core asks when it starts, for the resources that were running before it
if OWN ~= CORE then
    AddEventHandler("raven_core:console:ask", report)
end

--@ The lines

local function wanted(category, part, owner)
    if problems[category] and GetGameTimer() - began < COUNT_PROBLEMS_MS and (owner == nil or owner == OWN) then
        problems[category] = problems[category] + 1
        report()
    end

    return Console.shows(category, part, owner)
end

local function emit(category, part, owner, text, key)
    key = table.concat({ category, part or "", owner or "", key or text }, "\31")
    if not heldBack(key, category, part, owner, text) then
        put(category, part, owner, text)
    end
end

---@param category string
---@param part string?
---@param owner string? the resource the line is about, this one when left out
---@param text string finished text
function Console.write(category, part, owner, text)
    if wanted(category, part, owner) then
        emit(category, part, owner, tostring(text))
    end
end

--@ Console.error("bank", "could not pay %s: %s", name, err), the same for every category
for i = 1, #CATEGORIES do
    local category = CATEGORIES[i]

    Console[category] = function(part, text, ...)
        if wanted(category, part) then
            text = tostring(text)
            --@ Each cheat line counts for itself, so one player cannot hide another
            emit(category, part, nil, Console.format(text, ...), category ~= "cheat" and text or nil)
        end
    end
end

---A line that is never counted as repeated, for a loss that has to name every player
---@param category string
---@param part string
---@param text string
function Console.each(category, part, text, ...)
    if wanted(category, part) then
        put(category, part, nil, Console.format(text, ...))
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
