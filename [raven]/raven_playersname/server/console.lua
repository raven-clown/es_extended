--@ Lines in the server console. raven_core gives them their look and their switches, without it they are printed plain
local source <const> = LoadResourceFile("raven_core", "console.lua")
local chunk <const> = source and load(source, "@@raven_core/console.lua")

if not (chunk and pcall(chunk) and Console) then
    local QUIET <const> = { start = true, info = true }

    local function plain(text, ...)
        local ok, line = pcall(string.format, text, ...)
        print(ok and line or text)
    end

    Console = setmetatable({ reply = plain, loaded = function() end }, {
        __index = function(_, category)
            return function(part, text, ...)
                if not QUIET[category] then
                    plain(("%s, %s: %s"):format(category, part, text), ...)
                end
            end
        end,
    })
end

--@ The start report of a server without raven_core. Scripts that start together share one, the first that wakes up prints it.
--@ Config.StartReport in config.general.lua turns it off
local OWN <const> = GetCurrentResourceName()
local VERSIONS <const> = "https://github.com/raven-clown/es_extended/releases/latest/download/versions.json"
local PAGE <const> = "github.com/raven-clown/es_extended/releases"
local QUIET_MS <const> = 4000
local LONGEST_MS <const> = 5000
local LONGEST_ANSWER <const> = 65536
local MARK <const> = {
    "^5 ▄██████▄     ",
    "^5████▄▄█████▀▄ ",
    "^4▄▀▀████▀      ",
    "^4█▀  ▀▀██▄▄    ",
}

local entry <const> = { version = GetResourceMetadata(OWN, "version", 0) or "", loaded = {}, printed = false }
local began <const> = GetGameTimer()
local tell <const> = Console.loaded
local answers

function Console.loaded(count, what)
    entry.loaded[#entry.loaded + 1] = ("%s %s"):format(count, what)
    entry.ms = GetGameTimer() - began
    return tell(count, what)
end

AddEventHandler("raven:start:ask", function()
    TriggerEvent("raven:start:answer", OWN, entry)
end)

AddEventHandler("raven:start:answer", function(name, other)
    if answers and type(name) == "string" and type(other) == "table" and type(other.version) == "string" and type(other.loaded) == "table" then
        answers[name] = other
    end
end)

AddEventHandler("raven:start:printed", function(name)
    if name == OWN then
        entry.printed = true
    end
end)

local function numbersOf(text)
    local major, minor, patch = tostring(text):match("^(%d+)%.(%d+)%.(%d+)$")
    return major and { tonumber(major), tonumber(minor), tonumber(patch) }
end

---@return "latest" | "old" | "ahead" | nil state nil when it is not known
local function stateOf(mine, theirs)
    local a, b = numbersOf(mine), numbersOf(theirs)
    if not a or not b then
        return nil
    end
    for i = 1, 3 do
        if a[i] ~= b[i] then
            return a[i] < b[i] and "old" or "ahead"
        end
    end
    return "latest"
end

local function newestVersions()
    local answer = promise.new()
    PerformHttpRequest(VERSIONS, function(status, body)
        local ok, data = pcall(json.decode, status == 200 and type(body) == "string" and #body <= LONGEST_ANSWER and body or "null")
        answer:resolve(ok and type(data) == "table" and type(data.resources) == "table" and data.resources or false)
    end, "GET", "", { ["User-Agent"] = "raven" })
    SetTimeout(LONGEST_MS, function()
        answer:resolve(false)
    end)
    return Citizen.Await(answer) or {}
end

local function versionText(name, version, newest)
    local state = stateOf(version, newest[name])
    if state == "old" then
        return ("^3%s is out^7"):format(newest[name]), true
    end
    return state == "latest" and "^2latest^7" or state == "ahead" and "^7newer^7" or "^7", false
end

local function report(names, list, first, options)
    local newest = options.Updates ~= false and newestVersions() or {}
    local rows, old, known = {}, 0, false

    for i, name in ipairs(names) do
        local one = list[name]
        local text, isOld = versionText(name, one.version, newest)
        known = known or newest[name] ~= nil
        old = old + (isOld and 1 or 0)
        rows[i] = ("%-20s %-8s %-20s %8s  %s"):format(name, one.version, text, one.ms and one.ms .. " ms" or "", table.concat(one.loaded, ", "))
    end

    local updates = old > 0 and ("^3%d %s^7, %s"):format(old, old == 1 and "script has an update" or "scripts have an update", PAGE)
        or known and "^2everything is up to date^7" or ""

    if options.Mark == false or not first then
        for i = 1, #rows do
            print("^5▌^7" .. rows[i])
        end
        if old > 0 then
            print(updates)
        end
        return
    end

    local only = #names == 1 and list[names[1]]
    local beside = {
        only and ("^7%s ^5%s"):format(names[1], only.version) or "^7raven",
        only and ("^7%s%s"):format(table.concat(only.loaded, ", "), only.ms and (#only.loaded > 0 and ", ready after %d ms" or "ready after %d ms"):format(only.ms) or "")
            or ("^7%d scripts"):format(#names),
        updates,
        "",
    }

    print("^7")
    for i = 1, #MARK do
        print(("  %s  %s^7"):format(MARK[i], beside[i]))
    end
    print("^7")
    for i = 1, only and 0 or #rows do
        print("  ^5▌^7" .. rows[i])
    end
end

CreateThread(function()
    Wait(QUIET_MS)

    local core = GetResourceState("raven_core")
    local options = Config and Config.StartReport
    if core == "started" or core == "starting" or entry.printed or options == false then
        return
    end

    answers = {}
    TriggerEvent("raven:start:ask")
    local list, names, first = answers, {}, true
    answers = nil

    for name, one in pairs(list) do
        if one.printed then
            first = false
        else
            names[#names + 1] = name
        end
    end
    table.sort(names)

    --@ Said before the wait for the versions, so no other script prints the same ones
    for i = 1, #names do
        TriggerEvent("raven:start:printed", names[i])
    end
    report(names, list, first, type(options) == "table" and options or {})
end)
