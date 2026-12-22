--@ The start table and the command that switches lines while the server runs. The lines themselves are in console.lua
local config <const> = Console.config
local CONVAR <const> = "raven_console"
local quietMs <const> = config.Start.Quiet * 1000
local longestMs <const> = config.Start.Longest * 1000
local startedAt <const> = GetGameTimer()

local reports, waiting = {}, {}
local lastAt
local running = false

local function listOf(entries)
    local parts = {}

    for i = 1, #entries do
        parts[i] = ("%s^7 %s"):format(config.Accent ..Console.digits(entries[i][1]), entries[i][2])
    end

    return table.concat(parts, ", ")
end

local function troubleOf(entry)
    local parts = {}

    if (entry.errors or 0) > 0 then
        parts[#parts + 1] = ("^1%d %s^7"):format(entry.errors, entry.errors == 1 and "error" or "errors")
    end
    if (entry.warnings or 0) > 0 then
        parts[#parts + 1] = ("^3%d %s^7"):format(entry.warnings, entry.warnings == 1 and "warning" or "warnings")
    end

    return table.concat(parts, ", ")
end

local function rowOf(name, entry)
    local time = Console.time(entry.ms, "start")[1]
    local details = listOf(entry.loaded)
    local trouble = troubleOf(entry)

    if details ~= "" and trouble ~= "" then
        details = details .. ", "
    end

    return ("%-20s %-8s %12s  ^7%s%s"):format(name, entry.version, time, details, trouble)
end

local function printReports()
    local names = waiting
    waiting = {}

    for i = #names, 1, -1 do
        reports[names[i]].printed = true
        if not Console.shows("start", nil, names[i]) then
            table.remove(names, i)
        end
    end

    if #names > 1 then
        local total, started = GetNumResources(), 0
        for i = 0, total - 1 do
            if GetResourceState(GetResourceByFindIndex(i)) == "started" then
                started = started + 1
            end
        end

        local first, last = math.huge, 0
        for i = 1, #names do
            local entry = reports[names[i]]
            --@ Not the ones that were running long before the core was started again
            if entry.began >= startedAt - longestMs then
                first, last = math.min(first, entry.began), math.max(last, entry.began + entry.ms)
            end
        end
        first = math.min(first, last)

        Console.write("start", "summary", nil, Console.format("%d raven resources of %d started ones, ready after %s", #names, started, Console.time(last - first, "start")))
    end

    --@ One line each through put, not held back, so the table is always whole
    for i = 1, #names do
        Console.row("start", rowOf(names[i], reports[names[i]]))
    end
end

local function collect()
    if running then
        return
    end
    running = true

    CreateThread(function()
        local since = GetGameTimer()

        repeat
            Wait(250)
            local now = GetGameTimer()
            local quiet = now - lastAt >= quietMs and Core.DatabaseConnected
        until quiet or now - since >= longestMs

        running = false
        printReports()
    end)
end

AddEventHandler("raven_core:console:loaded", function(name, entry)
    if type(name) ~= "string" or type(entry) ~= "table" or type(entry.loaded) ~= "table" or not tonumber(entry.ms) or not tonumber(entry.began) then
        return
    end

    local known = reports[name]

    --@ A problem after the table is a line of its own already
    if known and known.printed and #known.loaded == #entry.loaded and entry.ms >= known.ms then
        return
    end

    if not known or known.printed then
        waiting[#waiting + 1] = name
    end

    reports[name] = entry
    lastAt = GetGameTimer()
    collect()
end)

AddEventHandler("onResourceStop", function(name)
    if not reports[name] then
        return
    end

    reports[name] = nil
    for i = #waiting, 1, -1 do
        if waiting[i] == name then
            table.remove(waiting, i)
        end
    end
end)

TriggerEvent("raven_core:console:ask")

--@ The command

local function describe()
    local rules = Console.rules()
    local parts, names = {}, {}

    for i = 1, #Console.categories do
        local name = Console.categories[i]
        parts[i] = ("%s^7 %s"):format(rules.show[name] ~= false and "^2on ^7" or "^1off", name)
    end
    for name in pairs(rules.show) do
        if not Console.isCategory(name) then
            names[#names + 1] = name
        end
    end
    table.sort(names)
    for i = 1, #names do
        parts[#parts + 1] = ("%s^7 %s"):format(rules.show[names[i]] and "^2on ^7" or "^1off", names[i])
    end

    print("  " .. table.concat(parts, "\n  ") .. "^7")

    if rules.only then
        local only = {}
        for name in pairs(rules.only) do
            only[#only + 1] = name
        end
        table.sort(only)
        Console.reply("only these are printed, and cheats: %s", table.concat(only, ", "))
    end
end

local function store(show, only)
    local parts = {}

    for name, on in pairs(show) do
        parts[#parts + 1] = ("%s=%d"):format(name, on and 1 or 0)
    end
    table.sort(parts)
    if only then
        parts[#parts + 1] = "only=" .. table.concat(only, ",")
    end

    SetConvar(CONVAR, table.concat(parts, " "))
end

---@param name string
---@return boolean true for a category, a resource that exists, or a part of one
local function isName(name)
    local resource = name:match("^([%w_%-]+):[%w_%-]+$") or name:match("^[%w_%-]+$")
    return resource ~= nil and (Console.isCategory(name) or GetResourceState(resource) ~= "missing")
end

if config.Command then
    RegisterCommand(config.Command, function(source, args)
        if source ~= 0 then
            return
        end

        local first, second = args[1], args[2]
        if not first then
            return describe()
        end

        if first == "reset" then
            SetConvar(CONVAR, "")
            return describe()
        end

        local show, only = Console.parse(GetConvar(CONVAR, ""))

        if first == "only" then
            only = {}
            for i = 2, #args do
                if not isName(args[i]) then
                    return Console.reply("there is no category or resource named %s", args[i])
                end
                only[#only + 1] = args[i]
            end
            store(show, only)
            return describe()
        end

        if not isName(first) then
            return Console.reply("there is no category or resource named %s", first)
        end
        if second ~= "on" and second ~= "off" then
            return Console.reply("%s %s on, or off", config.Command, first)
        end

        show[first] = second == "on"
        store(show, only)
        describe()
    end, true)
end
