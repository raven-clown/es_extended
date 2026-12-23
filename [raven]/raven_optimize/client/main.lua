local KEY <const> = "opt"
local OWN <const> = GetCurrentResourceName()
local NEAR <const> = Config.Distance + 0.0
local FAR <const> = NEAR + 10.0
local MISSING_MS <const> = 30000
local GAP <const> = math.max(50, tonumber(Config.SendGap) or 250)

local catalog = OptimizeProps.new({
    named = Config.Props or {},
    models = Config.Models or {},
    most = Config.MostProps,
    offset = Config.MostOffset,
    hash = joaat,
})

local mine = OptimizeProps.slots(Config.MostProps)
local shown = {}
local missing = {}
local drawn, later = {}, {}
local told = {}
local waiting, sentAt = false, -GAP

local function truthy(value)
    return value and value ~= 0
end

local function me()
    return GetPlayerServerId(PlayerId())
end

local function remove(object)
    if truthy(DoesEntityExist(object)) then
        DeleteEntity(object)
    end
end

local function drop(serverId)
    local entry = shown[serverId]
    if not entry then
        return
    end
    shown[serverId], entry.want = nil, {}
    for _, object in pairs(entry.objects) do
        remove(object)
    end
end

local function load(model)
    if not truthy(IsModelInCdimage(model)) then
        missing[model] = GetGameTimer() + MISSING_MS
        return false
    end
    RequestModel(model)
    local limit = GetGameTimer() + Config.LoadTime
    while not truthy(HasModelLoaded(model)) do
        if GetGameTimer() > limit then
            return false
        end
        Wait(10)
    end
    return true
end

local function make(entry, prop)
    entry.loading[prop.key] = true
    CreateThread(function()
        local ready = load(prop.model)
        entry.loading[prop.key] = nil
        if ready and entry.want[prop.key] and truthy(DoesEntityExist(entry.ped)) then
            local at = GetEntityCoords(entry.ped)
            local object = CreateObjectNoOffset(prop.model, at.x, at.y, at.z, false, false, false)
            if truthy(object) then
                SetEntityCollision(object, false, false)
                AttachEntityToEntity(object, entry.ped, GetPedBoneIndex(entry.ped, prop.bone), prop.x, prop.y, prop.z, prop.rx, prop.ry, prop.rz,
                    true, true, false, true, 1, true)
                if entry.hidden then
                    SetEntityVisible(object, false, false)
                end
                entry.objects[prop.key] = object
            end
        end
        SetModelAsNoLongerNeeded(prop.model)
    end)
end

--@ What a player should wear. The own props come from here and not from the server, so they do not wait for the ping
local function wanted(serverId, value)
    local lists = type(value) == "table" and value or {}
    local want = {}
    for i = 1, 2 do
        local list = catalog.list(i == 1 and serverId == me() and mine.packed() or lists[i])
        for _, prop in ipairs(list) do
            want[prop.key] = prop
        end
    end
    return want
end

local function draw(serverId, ped, value)
    local want = wanted(serverId, value)
    if not next(want) then
        return drop(serverId)
    end
    local entry = shown[serverId]
    if entry and entry.ped ~= ped then
        drop(serverId)
        entry = nil
    end
    if not entry then
        entry = { ped = ped, objects = {}, loading = {} }
        shown[serverId] = entry
    end
    entry.want = want
    for key, object in pairs(entry.objects) do
        if not want[key] or not truthy(DoesEntityExist(object)) or not truthy(IsEntityAttachedToEntity(object, ped)) then
            remove(object)
            entry.objects[key] = nil
        end
    end
    --@ Something attached does not hide with the ped
    local hidden = not truthy(IsEntityVisible(ped))
    if hidden ~= (entry.hidden or false) then
        entry.hidden = hidden
        for _, object in pairs(entry.objects) do
            SetEntityVisible(object, not hidden, false)
        end
    end
    for key, prop in pairs(want) do
        if not entry.objects[key] and not entry.loading[key] and GetGameTimer() >= (missing[prop.model] or 0) then
            make(entry, prop)
        end
    end
end

--@ value is given by the change of a state bag, reading it there still answers what was before
local function look(serverId, player, at, given, value)
    local ped = GetPlayerPed(player)
    if not truthy(ped) or not truthy(DoesEntityExist(ped))
        or #(GetEntityCoords(ped) - at) > (shown[serverId] and FAR or NEAR) then
        return drop(serverId)
    end
    if not given then
        value = Player(serverId).state[KEY]
    end
    draw(serverId, ped, value)
end

local function send()
    waiting, sentAt = false, GetGameTimer()
    TriggerServerEvent("raven_optimize:props", mine.packed())
end

local function changed()
    look(me(), PlayerId(), GetEntityCoords(PlayerPedId()))
    if waiting then
        return
    end
    local left = sentAt + GAP - GetGameTimer()
    if left <= 0 then
        return send()
    end
    waiting = true
    SetTimeout(left, send)
end

---@param slot string a name for this place, the same one again puts something else there
---@param what string|table a name from Config.Props, or { model, bone, pos, rot }
---@return boolean ok, string? why "off", "unknown", "wrong", "model", "offset" or "full"
exports("attach", function(slot, what)
    if not Config.ShareProps then
        return false, "off"
    end
    local packed, why = catalog.pack(what)
    if not packed then
        local name = type(what) == "table" and tostring(what.model) or tostring(what)
        if why == "model" and not told[name] then
            told[name] = true
            print(("^3%s is not in Config.Models of %s, so it is not shown through it^7"):format(name, OWN))
        end
        return false, why
    end
    if not mine.set(GetInvokingResource() or OWN, slot, packed) then
        return false, "full"
    end
    changed()
    return true
end)

---@return boolean ok false when there was nothing in the slot
exports("detach", function(slot)
    if not mine.clear(GetInvokingResource() or OWN, slot) then
        return false
    end
    changed()
    return true
end)

AddEventHandler("onClientResourceStop", function(resource)
    if mine.drop(resource) then
        changed()
    end
end)

--@ This one still comes for the resource itself, the one above comes too late to take the props away
AddEventHandler("onResourceStop", function(resource)
    if resource == OWN then
        for serverId in pairs(shown) do
            drop(serverId)
        end
    end
end)

if not Config.ShareProps then
    return
end

AddStateBagChangeHandler(KEY, nil, function(bagName, _, value)
    local serverId = tonumber(bagName:match("^player:(%d+)$"))
    local player = serverId and GetPlayerFromServerId(serverId) or -1
    if player == -1 or later[serverId] then
        return
    end
    local left = (drawn[serverId] or -GAP) + GAP - GetGameTimer()
    if left <= 0 then
        drawn[serverId] = GetGameTimer()
        return look(serverId, player, GetEntityCoords(PlayerPedId()), true, value)
    end
    --@ However often a state changes, a player is drawn again only once per gap
    later[serverId] = true
    SetTimeout(left, function()
        later[serverId], drawn[serverId] = nil, GetGameTimer()
        player = GetPlayerFromServerId(serverId)
        if player ~= -1 then
            look(serverId, player, GetEntityCoords(PlayerPedId()))
        end
    end)
end)

CreateThread(function()
    while true do
        Wait(Config.Scan)
        local at, here = GetEntityCoords(PlayerPedId()), {}
        for _, player in ipairs(GetActivePlayers()) do
            local serverId = GetPlayerServerId(player)
            here[serverId] = true
            look(serverId, player, at)
        end
        for serverId in pairs(shown) do
            if not here[serverId] then
                drop(serverId)
            end
        end
        for serverId in pairs(drawn) do
            if not here[serverId] then
                drawn[serverId] = nil
            end
        end
    end
end)
