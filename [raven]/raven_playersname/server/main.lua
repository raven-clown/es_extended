local OWN <const> = GetCurrentResourceName()
local STATE <const> = "raven_name:"
local MODE <const> = "raven_names"
local ASK_MS <const> = 700

local log = Config.Log or function() end
local texts = RavenNotice.new(Config.Locale)
local layers = NameLayers.new()
local askedAt = {}

local function saved()
    local value = Config.RememberMode and GetResourceKvpInt("mode") or 0
    --@ 0 is a server that never changed it
    return value > 0 and value - 1 or NameMode.with(0, Config.Mode)
end

--@ What staff chose is kept over a restart, what a script changed on top of it is not
local chosen = saved()
local current = chosen
GlobalState[MODE] = current

---@param edit fun(value: integer): integer
---@param keep boolean staff did it with the command
local function change(edit, keep, playerId, part, on)
    current = edit(current)
    GlobalState[MODE] = current
    if keep then
        chosen = edit(chosen)
        if Config.RememberMode then
            SetResourceKvpInt("mode", chosen + 1)
        end
    end
    RavenHooks.run("OnMode", playerId, NameMode.name(current), part, on)
end

local function changeMode(mode, keep, playerId)
    change(function(value)
        return NameMode.with(value, mode)
    end, keep, playerId)
end

local function changePart(part, on, keep, playerId)
    change(function(value)
        return NameMode.withPart(value, part, on)
    end, keep, playerId, part, on)
end

--@ The console reads the text, a player gets its number
local function tell(playerId, key, kind, ...)
    if playerId == 0 then
        Console.reply((texts.read(texts.pack(key, kind, ...))))
        return
    end
    TriggerClientEvent("raven_playersname:notice", playerId, texts.pack(key, kind, ...))
end

local function online(playerId)
    playerId = math.tointeger(tonumber(playerId))
    return playerId and playerId > 0 and GetPlayerName(playerId) and playerId or nil
end

--@ In the global state and not in the one of the player, because only the server can write there
local published = {}
local function publish(playerId, data)
    GlobalState[STATE .. playerId] = data
    published[playerId] = data and true or nil
end

local function mayUse(playerId, name)
    if playerId == 0 then
        return true
    end
    local ok = NameRules.fits(Config.Commands[name].who, Config.FrameworkPerson(playerId))
    --@ Natives such as IsPlayerAceAllowed answer 1, not true
    local answer = RavenHooks.ask("CanUse", false, playerId, name, ok)
    return answer and answer ~= 0 or false
end

local function command(name, run)
    local entry = Config.Commands[name]
    if not entry or not entry.name then
        return
    end
    RegisterCommand(entry.name, function(playerId, args)
        if not mayUse(playerId, name) then
            tell(playerId, "no_permission", "error")
            return
        end
        run(playerId, args, entry.name)
    end, false)
end

command("server", function(playerId, args, name)
    local what, word = (args[1] or ""):lower(), (args[2] or ""):lower()
    if NameMode.isMode(what) then
        changeMode(what, true, playerId)
        log(playerId, "mode", "Names for everyone", what)
        tell(playerId, "mode_" .. what, "success")
    elseif NameMode.isPart(what) and (word == "on" or word == "off") then
        changePart(what, word == "on", true, playerId)
        log(playerId, "part", "Names for everyone", ("%s %s"):format(what, word))
        tell(playerId, "part_" .. word, "success", what)
    else
        tell(playerId, "usage", "error", name)
    end
end)

command("hide", function(playerId, args)
    local target = online(args[1] or playerId)
    if not target then
        tell(playerId, "no_player", "error")
        return
    end
    local hidden = not layers.hidden(target, OWN)
    publish(target, layers.set(target, OWN, { hidden = hidden }))
    RavenHooks.run("OnHide", playerId, target, hidden)
    log(playerId, hidden and "hidden" or "shown", hidden and "Name hidden" or "Name shown", nil, target ~= playerId and target or nil)
    local word = hidden and "on" or "off"
    if target == playerId then
        tell(playerId, "hidden_" .. word, "success")
    else
        tell(playerId, "hidden_other_" .. word, "success", target)
    end
end)

--@ A player asks for the ping of the names on their screen and gets the numbers in the same order
RegisterNetEvent("raven_playersname:pings", function(serial, ids)
    local playerId = source
    local now = GetGameTimer()
    if math.type(serial) ~= "integer" or type(ids) ~= "table" or #ids > 32 or now - (askedAt[playerId] or -ASK_MS) < ASK_MS then
        return
    end
    askedAt[playerId] = now
    local part = Config.Parts.ping
    if not part or not NameMode.partOn(current, "ping") then
        return
    end
    --@ sameJob depends on the other player, the client checks that one
    local shared = type(part.see) == "table" and part.see.sameJob
    local own = part.own and #ids == 1 and ids[1] == playerId
    if part.see ~= true and not shared and not own and not NameRules.fits(part.see, Config.FrameworkPerson(playerId)) then
        return
    end
    local list = {}
    for i = 1, #ids do
        local id = online(ids[i])
        list[i] = id and GetPlayerPing(id) or 0
    end
    TriggerClientEvent("raven_playersname:pings", playerId, serial, list)
end)

--@ options = { name, tag, color, hidden }. A field that is false takes back what this resource set, a missing one stays
exports("set", function(playerId, options)
    local id = online(playerId)
    if not id or type(options) ~= "table" then
        return false
    end
    publish(id, layers.set(id, GetInvokingResource() or OWN, options))
    return true
end)

exports("clear", function(playerId)
    local id = online(playerId)
    if not id then
        return false
    end
    publish(id, layers.clear(id, GetInvokingResource() or OWN))
    return true
end)

--@ kind is "character" or "account", without it the name that shows: the one a script gave, else the one of Config.Name
exports("getName", function(playerId, kind)
    local id = online(playerId)
    if not id then
        return nil
    end
    local extra = kind ~= "account" and layers.read(id)
    if extra and extra.n then
        return extra.n
    end
    if (kind or Config.Name) == "account" then
        return GetPlayerName(id)
    end
    local person = Config.FrameworkPerson(id)
    return person and person.name or GetPlayerName(id)
end)

exports("isHidden", function(playerId)
    local id = online(playerId)
    local extra = id and layers.read(id)
    return extra ~= nil and extra.h == true
end)

exports("getMode", function()
    return NameMode.name(current)
end)

exports("setMode", function(mode)
    if not NameMode.isMode(mode) then
        return false
    end
    changeMode(mode, false, 0)
    return true
end)

exports("setPart", function(part, on)
    if not NameMode.isPart(part) then
        return false
    end
    changePart(part, on ~= false, false, 0)
    return true
end)

AddEventHandler("playerDropped", function()
    layers.drop(source)
    askedAt[source] = nil
    if published[source] then
        publish(source, nil)
    end
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == OWN then
        for playerId in pairs(published) do
            GlobalState[STATE .. playerId] = nil
        end
        return
    end
    for _, playerId in ipairs(layers.players(resource)) do
        publish(playerId, layers.clear(playerId, resource))
    end
end)
