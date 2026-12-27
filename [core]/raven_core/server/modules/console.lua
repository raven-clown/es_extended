--@ The start table and the command that switches lines while the server runs. The lines themselves are in console.lua
local config <const> = Console.config
local CONVAR <const> = "raven_console"
local quietMs <const> = config.Start.Quiet * 1000
local longestMs <const> = config.Start.Longest * 1000
local updatesMs <const> = config.Updates.Wait * 1000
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

local function versionOf(name, version)
    local state, newest = Updates.stateOf(name, version)

    if state == "latest" then
        return "^2latest"
    elseif state == "old" then
        return ("^3%s is out"):format(newest)
    elseif state == "ahead" then
        return "^7newer"
    end
    return "^7"
end

local function rowOf(name, entry)
    local time = Console.time(entry.ms, "start")[1]
    local details = listOf(entry.loaded)
    local trouble = troubleOf(entry)

    if details ~= "" and trouble ~= "" then
        details = details .. ", "
    end

    return ("%s▌^7%-20s %-8s %-16s %12s  ^7%s%s"):format(config.Accent, name, entry.version, versionOf(name, entry.version), time, details, trouble)
end

--@ Only blocks that every console font has
local MARK <const> = {
    "^5 ▄██████▄     ",
    "^5████▄▄█████▀▄ ",
    "^4▄▀▀████▀      ",
    "^4█▀  ▀▀██▄▄    ",
}

local marked = false

---@return string[] every script of the suite that runs, sorted. raven_lib and the shims have no start report but a version
local function scriptsRunning()
    local names, seen = {}, {}
    for i = 0, GetNumResources() - 1 do
        local name = GetResourceByFindIndex(i)
        if Updates.has(name) and GetResourceState(name) == "started" then
            names[#names + 1], seen[name] = name, true
        end
    end
    for name in pairs(reports) do
        if not seen[name] then
            names[#names + 1] = name
        end
    end
    table.sort(names)
    return names
end

local function versionRunning(name)
    return reports[name] and reports[name].version or GetResourceMetadata(name, "version", 0) or ""
end

local function updatesText()
    local old = 0

    if not Updates.known() then
        return config.Updates.Check and "the newest versions are not known right now" or nil
    end
    for _, name in ipairs(scriptsRunning()) do
        if Updates.stateOf(name, versionRunning(name)) == "old" then
            old = old + 1
        end
    end

    local release = Updates.newRelease()
    if release then
        return ("^3release %s is out^7, %s"):format(release, config.Updates.Page)
    elseif old > 0 then
        return ("^3%d %s^7, %s"):format(old, old == 1 and "script has an update" or "scripts have an update", config.Updates.Page)
    end
    return "^2everything is up to date^7"
end

local function printMark(summary)
    local release = Updates.release
    local beside = {
        ("^7%s%s"):format(config.Start.Name, release and (" %s%s^7"):format(config.Accent, release) or ""),
        "^7" .. summary,
        "^7" .. (updatesText() or ""),
        "",
    }

    print("^7")
    for i = 1, #MARK do
        print(("  %s  %s^7"):format(MARK[i], beside[i]))
    end
    print("^7")
end

local function printSummary(names)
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

    local summary = Console.format("%d raven %s of %d started ones, ready after %s", #names, #names == 1 and "resource" or "resources", started, Console.time(last - first, "start"))
    if config.Start.Mark and not marked then
        marked = true
        return printMark(summary)
    end

    Console.write("start", "summary", nil, summary)
    local updates = Updates.known() and updatesText()
    if updates then
        Console.write("start", "updates", nil, updates)
    end
end

local function printTable(names)
    local first = config.Start.Mark and not marked and #names > 0
    if (first or #names > 1) and Console.shows("start", "summary") then
        printSummary(names)
    end

    --@ One line each through put, not held back, so the table is always whole
    for i = 1, #names do
        Console.row("start", rowOf(names[i], reports[names[i]]))
    end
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

    printTable(names)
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
            local rest = now - lastAt
            local quiet = rest >= quietMs and Core.DatabaseConnected
            if quiet and not Updates.done() then
                quiet = rest >= quietMs + updatesMs
            end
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

--@ Asked for by hand, so it is printed whatever is switched off
local function showVersions()
    Updates.ask(true)

    CreateThread(function()
        local since = GetGameTimer()
        while not Updates.done() and GetGameTimer() - since < updatesMs do
            Wait(100)
        end

        for _, name in ipairs(scriptsRunning()) do
            local version = versionRunning(name)
            print(("  %s▌^7%-20s %-8s %s^7"):format(config.Accent, name, version, versionOf(name, version)))
        end
        local text = updatesText()
        if text then
            print(("  %s^7"):format(text))
        end
    end)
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

        if first == "versions" then
            return showVersions()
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
