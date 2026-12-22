local OWN <const> = GetCurrentResourceName()
local STATE <const> = "raven_name"
local MODE <const> = "raven_names"
local HEAD <const> = 0x796E
local HAS_LOS <const> = 17
--@ How long a label takes to come and go, in ms
local COME <const>, GO <const> = 250, 150
local PERSON_MS <const> = 1000

local texts = RavenNotice.new(Config.Locale)
local labels = NameLabel.new(Config)
local slots = NameSlots.new()
local ownId = GetPlayerServerId(PlayerId())
local most <const> = math.max(1, math.min(NameSlots.COUNT, math.floor(tonumber(Config.Max) or 24)))
local armorColor = labels.color(Config.ArmorColor, "accent")

local on, pingOn, holding = Config.ShowAtStart ~= false, true, false
--@ A script turned names on for good while Config.Show is "hold"
local pinned = false
--@ The resources that want no names on screen
local hiders = {}
--@ showing is what the key and the rules say, visible also knows menus and vehicles
local showing, visible, drawing = false, false, false
--@ entries by server id, order the same ones from near to far
local entries, order = {}, {}
local people = {}
local pings, askedAt, allAt, asked, askSerial = {}, 0, 0, {}, 0

--@ Natives answer 1, not true
local function yes(value)
    return value and value ~= 0 or false
end

local function notify(key, kind, ...)
    local text = texts.read(texts.pack(key, kind, ...))
    RavenHooks.run("Notify", text, kind, key)
end

local function person(serverId)
    local now = GetGameTimer()
    local known = people[serverId]
    if not known or now >= known.till then
        known = Config.FrameworkPerson(serverId) or {}
        known.extra = NameLayers.clean(Player(serverId).state[STATE])
        known.till = now + PERSON_MS
        people[serverId] = known
    end
    return known
end

local function accountName(serverId)
    local player = GetPlayerFromServerId(serverId)
    return player ~= -1 and GetPlayerName(player) or nil
end

local function nameOf(serverId, kind)
    local known = person(serverId)
    if kind ~= "account" and known.extra.n then
        return known.extra.n
    end
    if (kind or Config.Name) == "account" then
        return accountName(serverId)
    end
    return known.name or accountName(serverId)
end

local function allowed()
    local viewer = person(ownId)
    if next(hiders) or not NameRules.fits(Config.Viewers, viewer) then
        return false
    end
    local mode = NameMode.name(GlobalState[MODE])
    if mode == "off" or mode == "staff" and not NameRules.fits(Config.Staff, viewer) then
        return false
    end
    if Config.Show == "hold" then
        return holding or pinned
    end
    return on
end

local function covered()
    local ped = PlayerPedId()
    return Config.HideWhen.selfInVehicle and yes(IsPedInAnyVehicle(ped, false))
        or Config.HideWhen.selfAiming and yes(IsPlayerFreeAiming(PlayerId()))
        or yes(RavenHooks.ask("Hidden", false))
end

local function leftOut(serverId, ped)
    local when = Config.HideWhen
    return not yes(IsEntityVisible(ped))
        or when.inVehicle and yes(IsPedInAnyVehicle(ped, false))
        or when.sneaking and yes(GetPedStealthMovement(ped))
        or when.dead and yes(RavenHooks.ask("Dead", false, serverId, ped))
end

local function masked(ped)
    if not Config.Mask.enable then
        return false
    end
    local mask = GetPedDrawableVariation(ped, 1)
    for i = 1, #Config.Mask.ignore do
        if Config.Mask.ignore[i] == mask then
            return false
        end
    end
    return true
end

--@ Everyone close enough, the nearest first
local function around(viewer)
    local me = PlayerPedId()
    local at = GetEntityCoords(me)
    local list = {}
    local players = GetActivePlayers()
    for i = 1, #players do
        local player = players[i]
        local ped = GetPlayerPed(player)
        local own = ped == me
        if ped ~= 0 and (not own or NameRules.fits(Config.Self, viewer)) then
            local distance = own and 0.0 or #(GetEntityCoords(ped) - at)
            if distance <= Config.Distance then
                list[#list + 1] = { id = GetPlayerServerId(player), player = player, ped = ped, own = own, distance = distance }
            end
        end
    end
    table.sort(list, function(a, b)
        return a.distance < b.distance
    end)
    return list
end

---@return table? label, boolean? wantsPing
local function describe(one, viewer, value)
    local target = person(one.id)
    local extra = target.extra
    if not one.own and not NameRules.visible(Config, viewer, target, extra.h) then
        return nil
    end
    local may = {}
    local function shows(part)
        if may[part] == nil then
            may[part] = NameMode.partOn(value, part) and (part ~= "ping" or pingOn)
                and NameRules.part(Config.Parts[part], viewer, target, one.own, one.distance)
        end
        return may[part]
    end

    local tag = extra.t
    if not tag then
        local entry = NameRules.first(Config.AutoTags, target, viewer)
        tag = entry and entry.tag
    end
    local shade = extra.c
    if not shade then
        local entry = NameRules.first(Config.NameColors, target, viewer)
        shade = entry and entry.color
    end
    local about = {
        id = one.id,
        name = nameOf(one.id),
        account = accountName(one.id),
        group = target.group,
        job = target.job,
        grade = target.grade,
        ping = pings[one.id] or nil,
        tag = tag,
        color = shade,
        health = shows("health") and RavenHooks.ask("Health", nil, one.id, one.ped) or nil,
        armor = shows("armor") and RavenHooks.ask("Armor", nil, one.id, one.ped) or nil,
        talking = shows("talking") and yes(RavenHooks.ask("Talking", false, one.id, one.player)),
    }
    if not one.own and masked(one.ped) and not NameRules.fits(Config.Mask.see, viewer, target) then
        about.name, about.account = Config.Locale.unknown, nil
    end
    if not RavenHooks.allow("WillShowName", one.id, one.ped, about) then
        return nil
    end
    return labels.build(about, shows), shows("ping")
end

local function draw()
    if drawing then
        return
    end
    drawing = true
    CreateThread(function()
        while #order > 0 do
            local at = GetEntityCoords(PlayerPedId())
            local passed = GetFrameTime() * 1000.0
            for i = #order, 1, -1 do
                local entry = order[i]
                entry.strength = entry.leaving and entry.strength - passed / GO or math.min(1.0, entry.strength + passed / COME)
                if entry.strength <= 0.0 or not DoesEntityExist(entry.ped) then
                    table.remove(order, i)
                    entries[entry.id] = nil
                    slots.free(entry.id)
                else
                    local head = GetPedBoneCoords(entry.ped, HEAD, 0.0, 0.0, 0.0)
                    local scale, alpha = labels.far(#(head - at), entry.own and 1000.0 or Config.Distance)
                    NameDraw.label(entry, head, scale, alpha * entry.strength)
                end
            end
            NameDraw.done()
            Wait(0)
        end
        drawing = false
    end)
end

local function leave(keep)
    for id, entry in pairs(entries) do
        entry.leaving = not (keep and keep[id]) or nil
    end
end

--@ Asks for the ping of new names at once and of the others now and then. The server answers with the numbers alone
local function askPings(wanted)
    local now = GetGameTimer()
    if #wanted == 0 or now - askedAt < 1000 then
        return
    end
    local all = now - allAt >= math.max(1, Config.PingSeconds) * 1000
    local ids = {}
    for i = 1, #wanted do
        if all or pings[wanted[i]] == nil then
            ids[#ids + 1] = wanted[i]
        end
    end
    if #ids == 0 then
        return
    end
    for i = 1, #ids do
        pings[ids[i]] = pings[ids[i]] or false
    end
    askedAt, askSerial = now, askSerial % 255 + 1
    allAt = all and now or allAt
    asked = ids
    TriggerServerEvent("raven_playersname:pings", askSerial, ids)
end

local function look()
    local viewer = person(ownId)
    local value = GlobalState[MODE]
    local through = NameRules.fits(Config.ThroughWalls, viewer)
    local me = PlayerPedId()
    local list = around(viewer)
    local keep, wantPing, count = {}, {}, 0
    NameDraw.measure()
    for i = 1, #list do
        if count >= most then
            break
        end
        local one = list[i]
        if not leftOut(one.id, one.ped) and (one.own or through or yes(HasEntityClearLosToEntity(me, one.ped, HAS_LOS))) then
            local label, ping = describe(one, viewer, value)
            local place = label and slots.take(one.id)
            if place then
                count = count + 1
                keep[one.id] = true
                if ping then
                    wantPing[#wantPing + 1] = one.id
                end
                local entry = entries[one.id]
                if not entry then
                    entry = { id = one.id, strength = 0.0, armorColor = armorColor }
                    entries[one.id] = entry
                end
                entry.ped, entry.own, entry.place, entry.label, entry.distance = one.ped, one.own, place, label, one.distance
                NameDraw.put(entry, slots.change(one.id, labels.key(label), label))
            end
        end
    end
    leave(keep)
    local sorted = {}
    for _, entry in pairs(entries) do
        sorted[#sorted + 1] = entry
    end
    table.sort(sorted, function(a, b)
        return a.distance < b.distance
    end)
    order = sorted
    askPings(wantPing)
    if #order > 0 then
        draw()
    end
end

local function repaint()
    slots.forget()
    for id, entry in pairs(entries) do
        NameDraw.put(entry, slots.change(id, labels.key(entry.label), entry.label))
    end
end

CreateThread(function()
    while true do
        local may = allowed()
        if may ~= showing then
            showing = may
            RavenHooks.run("OnToggled", may)
        end
        visible = may and not covered()
        if visible then
            NameDraw.start(repaint)
            look()
        else
            leave()
        end
        Wait(may and math.max(50, tonumber(Config.Refresh) or 200) or 300)
    end
end)

--@ Forgets players who are gone
CreateThread(function()
    while true do
        Wait(60000)
        for id in pairs(people) do
            if id ~= ownId and GetPlayerFromServerId(id) == -1 then
                people[id], pings[id] = nil, nil
            end
        end
    end
end)

AddStateBagChangeHandler(STATE, nil, function(bagName)
    local id = tonumber(bagName:match("^player:(%d+)$"))
    if id and people[id] then
        people[id].till = 0
    end
end)

RegisterNetEvent("raven_playersname:pings", function(serial, list)
    if serial ~= askSerial or type(list) ~= "table" then
        return
    end
    for i = 1, #asked do
        pings[asked[i]] = tonumber(list[i]) or false
    end
end)

RegisterNetEvent("raven_playersname:notice", function(...)
    local text, kind, key = texts.read(...)
    RavenHooks.run("Notify", text, kind, key)
end)

local function remember(key, value)
    if Config.RememberChoice then
        SetResourceKvpInt(key, value and 1 or 2)
    end
end

local function recall(key, fallback)
    local saved = Config.RememberChoice and GetResourceKvpInt(key) or 0
    if saved == 0 then
        return fallback
    end
    return saved == 1
end

local function setNames(value)
    on = value
    remember("names", value)
end

local function bind(entry, label, press, release)
    if not entry or not entry.name then
        return
    end
    local command = entry.name
    if release then
        RegisterCommand("-" .. command, release, false)
        command = "+" .. command
    end
    RegisterCommand(command, press, false)
    if entry.key then
        RegisterKeyMapping(command, label, "keyboard", entry.key)
    end
end

on, pingOn = recall("names", on), recall("ping", pingOn)

if Config.Show == "hold" then
    bind(Config.Commands.toggle, Config.Locale.key_hold, function()
        holding = true
    end, function()
        holding = false
    end)
else
    bind(Config.Commands.toggle, Config.Locale.key_toggle, function()
        setNames(not on)
        notify(on and "names_on" or "names_off", "info")
    end)
end
bind(Config.Commands.ping, Config.Locale.key_ping, function()
    pingOn = not pingOn
    remember("ping", pingOn)
    notify(pingOn and "ping_on" or "ping_off", "info")
end)

exports("getName", nameOf)
exports("getPing", function(serverId)
    return pings[serverId] or nil
end)
exports("isShown", function()
    return visible
end)
exports("show", function(value)
    if Config.Show == "hold" then
        pinned = value ~= false
        return
    end
    setNames(value ~= false)
end)
--@ Names come back when no resource hides them any more
exports("hide", function(value)
    hiders[GetInvokingResource() or OWN] = value ~= false or nil
end)

AddEventHandler("onClientResourceStop", function(resource)
    hiders[resource] = nil
end)
