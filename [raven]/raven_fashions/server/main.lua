local Rules = FashionRules

local KEY <const> = Config.StateKey
local META <const> = Config.MetaKey
local CAP <const> = math.max(1, math.tointeger(Config.MaxWorn) or 6)
local COOLDOWN <const> = Config.UseCooldown or 750
local RESTORE_LIMIT <const> = 5
local RESTORE_WINDOW <const> = 10000
local RESTORE_DELAY <const> = 1000

local catalog = Rules.catalog(Config.Items)
local players = {}
local guards = {}

local notify, count = Config.FrameworkNotify, Config.FrameworkCount
local log = Config.FrameworkLog or function() end

local function owns(playerId)
    return function(name)
        return count(playerId, name) > 0
    end
end

local function copy(list)
    local out = {}
    for i = 1, #list do
        out[i] = list[i]
    end
    return out
end

local function same(a, b)
    if #a ~= #b then
        return false
    end
    for i = 1, #a do
        if a[i] ~= b[i] then
            return false
        end
    end
    return true
end

local function publish(playerId, entry)
    local list = entry.hidden and {} or Rules.encode(catalog, entry.worn)
    local sig = Rules.signature(list)
    if entry.sig == sig then
        return
    end
    entry.sig, entry.list = sig, list
    Player(playerId).state:set(KEY, list, true)
end

local function save(playerId, entry)
    Config.FrameworkSetMeta(playerId, META, Rules.toMeta(entry.worn, entry.hidden))
end

local function commit(playerId, entry, worn, reason)
    local changed = not same(entry.worn, worn)
    entry.worn = worn
    if changed or reason == "hide" then
        save(playerId, entry)
    end
    publish(playerId, entry)
    if changed or reason == "hide" then
        RavenHooks.run("OnChanged", playerId, copy(worn), entry.hidden, reason)
        if reason == "hide" then
            log("Hidden", entry.hidden and "hid what they wear" or "shows what they wear again", playerId)
        else
            log("Worn", ("wears %s (%s)"):format(#worn > 0 and table.concat(worn, ", ") or "nothing", tostring(reason)), playerId)
        end
    end
end

local function lost(playerId, names)
    for i = 1, #names do
        notify(playerId, "lost", "info", names[i])
    end
end

local function attach(playerId, job, metadata)
    if type(job) ~= "table" then
        return
    end
    local saved, hidden = Rules.fromMeta(type(metadata) == "table" and metadata[META] or nil)
    local bag = Player(playerId).state[KEY]
    local entry = players[playerId] or { next = 0 }
    entry.job, entry.grade, entry.hidden = job.name, job.grade, hidden
    entry.worn = saved
    entry.sig = Rules.signature(bag) or (bag == nil and "" or nil)
    entry.list = type(bag) == "table" and bag or {}
    players[playerId] = entry
    local kept, removed = Rules.prune(catalog, saved, { has = owns(playerId), job = entry.job, grade = entry.grade, cap = CAP })
    commit(playerId, entry, kept, "load")
    if #removed > 0 then
        lost(playerId, removed)
    end
end

local function detach(playerId)
    local entry = players[playerId]
    players[playerId] = nil
    if entry and entry.sig ~= "" and GetPlayerName(playerId) then
        Player(playerId).state:set(KEY, {}, true)
    end
end

local REASONS <const> = { missing = "no_item", job = "wrong_job", cap = "cap" }

local function wear(playerId, name, reason)
    local entry = players[playerId]
    if not entry then
        return false, "offline"
    end
    local wearing = Rules.wearing(entry.worn, name)
    local result = Rules.wear(catalog, entry.worn, name, {
        has = wearing or count(playerId, name) > 0,
        job = entry.job,
        grade = entry.grade,
        cap = CAP,
    })
    if not result.ok then
        return false, result.reason
    end
    if not wearing then
        local before = entry.worn
        local may, why = RavenHooks.allow("WillWear", playerId, name, reason)
        if not may then
            return false, "refused", why
        end
        --@ The hook may have waited, and the player may have left or changed clothes meanwhile
        if players[playerId] ~= entry or entry.worn ~= before then
            return false, "refused"
        end
    end
    commit(playerId, entry, result.worn, reason)
    return true, result
end

local function ready(entry)
    local now = GetGameTimer()
    if now < entry.next then
        return false
    end
    entry.next = now + COOLDOWN
    return true
end

local function use(playerId, name)
    local entry = players[playerId]
    if not entry or not ready(entry) then
        return
    end
    local ok, result, why = wear(playerId, name, "use")
    if not ok then
        if why then
            return notify(playerId, why, "error")
        end
        if REASONS[result] then
            notify(playerId, REASONS[result], "error", result == "cap" and CAP or name)
        end
        return
    end
    if result.action == "off" then
        notify(playerId, "taken_off", "info", name)
    elseif result.action == "swap" then
        notify(playerId, "swapped", "success", name, result.removed[1])
    else
        notify(playerId, "worn", "success", name)
    end
end

local function takeOff(playerId, name, reason)
    local entry = players[playerId]
    if not entry or not Rules.wearing(entry.worn, name) then
        return false
    end
    commit(playerId, entry, Rules.without(entry.worn, name), reason)
    return true
end

local function clear(playerId, reason)
    local entry = players[playerId]
    if not entry then
        return false
    end
    commit(playerId, entry, {}, reason)
    return true
end

local function setHidden(playerId, hidden)
    local entry = players[playerId]
    if not entry then
        return false
    end
    if entry.hidden == (hidden == true) then
        return true
    end
    entry.hidden = hidden == true
    commit(playerId, entry, entry.worn, "hide")
    return true
end

for _, name in ipairs(catalog.names) do
    Config.FrameworkUsable(name, function(playerId)
        use(playerId, name)
    end)
end

AddEventHandler(Config.EventRoute.playerLoaded, function(playerId, player)
    local character = Config.FrameworkCharacter(playerId, player)
    if character then
        attach(playerId, character.job, character.metadata)
    end
end)

AddEventHandler(Config.EventRoute.playerDropped, function(playerId)
    detach(playerId)
end)

AddEventHandler("playerDropped", function()
    players[source] = nil
    guards[source] = nil
end)

AddEventHandler(Config.EventRoute.setJob, function(playerId, job)
    local entry = players[playerId]
    if not entry or type(job) ~= "table" then
        return
    end
    entry.job, entry.grade = job.name, job.grade
    if #entry.worn == 0 then
        return
    end
    local kept, removed = Rules.prune(catalog, entry.worn, {
        has = function() return true end,
        job = entry.job,
        grade = entry.grade,
        cap = CAP,
    })
    if #removed > 0 then
        commit(playerId, entry, kept, "job")
        lost(playerId, removed)
    end
end)

AddEventHandler(Config.EventRoute.itemRemoved, function(playerId, name, left)
    if (tonumber(left) or 0) > 0 then
        return
    end
    if takeOff(playerId, name, "lost") then
        lost(playerId, { name })
    end
end)

local EMPTY <const> = {}

local function expected(playerId)
    local entry = players[playerId]
    if entry then
        return entry.sig, entry.list
    end
    return "", EMPTY
end

local function restore(playerId)
    local sig, list = expected(playerId)
    if GetPlayerName(playerId) and Rules.signature(Player(playerId).state[KEY]) ~= sig then
        Player(playerId).state:set(KEY, list, true)
    end
end

AddStateBagChangeHandler(KEY, nil, function(bagName, _, value)
    local playerId = GetPlayerFromStateBagName(bagName)
    if playerId == 0 then
        return
    end
    local sig = expected(playerId)
    if Rules.signature(value) == sig then
        return
    end
    SetTimeout(0, function()
        if expected(playerId) ~= sig or not GetPlayerName(playerId) then
            return
        end
        local now = GetGameTimer()
        local guard = guards[playerId]
        if not guard or now > guard.window then
            guard = { window = now + RESTORE_WINDOW, restores = 0 }
            guards[playerId] = guard
        end
        guard.restores = guard.restores + 1
        if guard.restores <= RESTORE_LIMIT then
            restore(playerId)
        elseif not guard.pending then
            guard.pending = true
            SetTimeout(RESTORE_DELAY, function()
                guard.pending = nil
                restore(playerId)
            end)
        end
        if guard.restores == 1 then
            Config.FrameworkFlag(playerId, KEY)
        end
    end)
end)

local function command(name, fn)
    if type(name) == "string" and name ~= "" then
        RegisterCommand(name, function(playerId)
            local entry = playerId ~= 0 and players[playerId]
            if entry and ready(entry) then
                fn(playerId, entry)
            end
        end, false)
    end
end

command(Config.Commands.hide, function(playerId, entry)
    if setHidden(playerId, not entry.hidden) then
        notify(playerId, entry.hidden and "hidden" or "shown", "info")
    end
end)

command(Config.Commands.clear, function(playerId, entry)
    if #entry.worn > 0 and clear(playerId, "clear") then
        notify(playerId, "cleared", "info")
    end
end)

local function checkNames()
    local known = Config.FrameworkItems()
    if known then
        for _, name in ipairs(catalog.names) do
            if not known[name] then
                Console.warning("config", "item %s is not in the items table", name)
            end
        end
    end
end

AddEventHandler(Config.EventRoute.ready, checkNames)
checkNames()

Console.loaded(#catalog.names, "items to wear")

CreateThread(function()
    for _, name in ipairs(catalog.skipped) do
        Console.warning("config", "%s has no model and is left out", name)
    end
    local n = 0
    for _, id in ipairs(GetPlayers()) do
        local playerId = tonumber(id)
        if playerId and not players[playerId] then
            local character = Config.FrameworkCharacter(playerId)
            if character then
                attach(playerId, character.job, character.metadata)
            else
                local bag = Player(playerId).state[KEY]
                if bag ~= nil and Rules.signature(bag) ~= "" then
                    Player(playerId).state:set(KEY, {}, true)
                end
            end
        end
        n = n + 1
        if n % 100 == 0 then
            Wait(0)
        end
    end
end)

exports("getWorn", function(playerId)
    local entry = players[tonumber(playerId)]
    return entry and copy(entry.worn) or {}
end)

exports("isWearing", function(playerId, name)
    local entry = players[tonumber(playerId)]
    return entry ~= nil and Rules.wearing(entry.worn, name)
end)

exports("isHidden", function(playerId)
    local entry = players[tonumber(playerId)]
    return entry ~= nil and entry.hidden
end)

exports("wear", function(playerId, name)
    playerId = tonumber(playerId)
    local entry = players[playerId]
    if not entry or type(name) ~= "string" or Rules.wearing(entry.worn, name) then
        return false, entry and "wearing" or "offline"
    end
    local ok, result = wear(playerId, name, "export")
    return ok, not ok and result or nil
end)

exports("takeOff", function(playerId, name)
    return takeOff(tonumber(playerId), name, "export")
end)

exports("takeOffAll", function(playerId)
    return clear(tonumber(playerId), "export")
end)

exports("setHidden", function(playerId, hidden)
    return setHidden(tonumber(playerId), hidden)
end)

exports("items", function()
    return copy(catalog.names)
end)
