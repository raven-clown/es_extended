local Rules = FashionRules

local KEY <const> = Config.StateKey
local CAP <const> = math.max(1, math.tointeger(Config.MaxWorn) or 6)
local NEAR <const> = (Config.Distance or 60.0) + 0.0
local FAR <const> = NEAR + (Config.Margin or 10.0)
local SCAN <const> = Config.ScanInterval or 1000
local TIMEOUT <const> = Config.LoadTimeout or 5000

local catalog = Rules.catalog(Config.Items)

local notice = RavenNotice.new(Config.Locale, function(value)
    local def = catalog.defs[value]
    return def and def.label or Config.FrameworkItemLabel(value)
end)

RegisterNetEvent("raven_fashions:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

local hashes = {}
local known = {}
local marks = {}
local shown = {}
local queue, queued = {}, {}
local busy = false
local hiddenHere = false
local tick = 0

local function hash(model)
    local h = hashes[model]
    if not h then
        h = type(model) == "number" and model or joaat(model)
        hashes[model] = h
    end
    return h
end

local function pedOf(serverId)
    local player = GetPlayerFromServerId(serverId)
    if player == -1 then
        return 0
    end
    return GetPlayerPed(player)
end

local function read(serverId)
    local list = Rules.sanitize(catalog, Player(serverId).state[KEY], CAP)
    return #list > 0 and list or false
end

local function remove(objects)
    for i = 1, #objects do
        if DoesEntityExist(objects[i]) then
            DeleteEntity(objects[i])
        end
    end
end

local function clear(serverId)
    local entry = shown[serverId]
    if not entry then
        return
    end
    shown[serverId] = nil
    for _, objects in pairs(entry.props) do
        remove(objects)
    end
end

local function attach(obj, ped, p)
    AttachEntityToEntity(obj, ped, GetPedBoneIndex(ped, p.bone), p.pos[1], p.pos[2], p.pos[3], p.rot[1], p.rot[2], p.rot[3], true, p.soft, false, true, p.order, p.fix)
end

local function attachItem(objects, index, ped)
    local def = catalog.defs[catalog.names[index]]
    for i = 1, #objects do
        local p = def.props[objects.slots[i]]
        if p then
            attach(objects[i], ped, p)
        end
    end
end

local function broken(entry, ped)
    for _, objects in pairs(entry.props) do
        for i = 1, #objects do
            local obj = objects[i]
            if not DoesEntityExist(obj) or not IsEntityAttachedToEntity(obj, ped) then
                return true
            end
        end
    end
    return false
end

local function visible(entry, ped)
    local show = not hiddenHere and IsEntityVisible(ped)
    if entry.visible == show then
        return
    end
    entry.visible = show
    for _, objects in pairs(entry.props) do
        for i = 1, #objects do
            SetEntityVisible(objects[i], show, false)
        end
    end
end

local function repair(entry, ped)
    local moved = entry.ped ~= ped
    entry.ped = ped
    for index, objects in pairs(entry.props) do
        local intact = true
        for i = 1, #objects do
            if not DoesEntityExist(objects[i]) then
                intact = false
                break
            end
        end
        if not intact then
            remove(objects)
            entry.props[index] = nil
        elseif moved then
            attachItem(objects, index, ped)
        else
            for i = 1, #objects do
                if not IsEntityAttachedToEntity(objects[i], ped) then
                    attachItem(objects, index, ped)
                    break
                end
            end
        end
    end
    if moved then
        entry.visible = nil
    end
end

local function load(models)
    local loading = {}
    for i = 1, #models do
        local h = hash(models[i])
        if IsModelInCdimage(h) then
            RequestModel(h)
            loading[#loading + 1] = h
        end
    end
    local deadline = GetGameTimer() + TIMEOUT
    while GetGameTimer() < deadline do
        local done = true
        for i = 1, #loading do
            if not HasModelLoaded(loading[i]) then
                done = false
                break
            end
        end
        if done then
            break
        end
        Wait(0)
    end
    return loading
end

local function release(loading)
    for i = 1, #loading do
        SetModelAsNoLongerNeeded(loading[i])
    end
end

local function create(index, ped, coords)
    local def = catalog.defs[catalog.names[index]]
    local objects = { slots = {} }
    for i = 1, #def.props do
        local p = def.props[i]
        local h = hash(p.model)
        if HasModelLoaded(h) then
            local obj = CreateObjectNoOffset(h, coords.x, coords.y, coords.z, false, false, false)
            if obj ~= 0 then
                SetEntityCollision(obj, false, false)
                attach(obj, ped, p)
                objects[#objects + 1] = obj
                objects.slots[#objects] = i
            end
        end
    end
    return objects
end

local function render(serverId)
    local want = known[serverId]
    local ped = pedOf(serverId)
    local entry = shown[serverId]
    if not want or ped == 0 or not DoesEntityExist(ped)
        or #(GetEntityCoords(ped) - GetEntityCoords(PlayerPedId())) > (entry and FAR or NEAR) then
        return clear(serverId)
    end
    if not entry then
        entry = { ped = ped, props = {} }
        shown[serverId] = entry
    end
    repair(entry, ped)
    local add, drop = Rules.diff(entry.props, want)
    for i = 1, #drop do
        remove(entry.props[drop[i]])
        entry.props[drop[i]] = nil
    end
    if #add > 0 then
        local loading = load(Rules.models(catalog, add))
        ped = pedOf(serverId)
        want = known[serverId]
        if shown[serverId] == entry and want and ped ~= 0 and DoesEntityExist(ped) then
            repair(entry, ped)
            local still = {}
            for i = 1, #want do
                still[want[i]] = true
            end
            local coords = GetEntityCoords(ped)
            for i = 1, #add do
                local index = add[i]
                if still[index] and not entry.props[index] then
                    entry.props[index] = create(index, ped, coords)
                end
            end
            entry.visible = nil
        end
        release(loading)
    end
    if shown[serverId] == entry and DoesEntityExist(entry.ped) then
        visible(entry, entry.ped)
    end
end

local function work()
    while #queue > 0 do
        local serverId = table.remove(queue, 1)
        queued[serverId] = nil
        local ok, err = pcall(render, serverId)
        if not ok then
            print(("^1[raven_fashions] render %s failed: %s^7"):format(serverId, err))
        end
    end
    busy = false
end

local function request(serverId)
    if queued[serverId] then
        return
    end
    queued[serverId] = true
    queue[#queue + 1] = serverId
    if not busy then
        busy = true
        CreateThread(work)
    end
end

AddStateBagChangeHandler(KEY, nil, function(bagName, _, value)
    local serverId = tonumber(bagName:match("^player:(%d+)$"))
    if not serverId or known[serverId] == nil then
        return
    end
    local list = Rules.sanitize(catalog, value, CAP)
    known[serverId] = #list > 0 and list or false
    request(serverId)
end)

CreateThread(function()
    while true do
        Wait(SCAN)
        tick = tick + 1
        local origin = GetEntityCoords(PlayerPedId())
        for serverId, entry in pairs(shown) do
            if not queued[serverId] then
                local ped = pedOf(serverId)
                if ped == 0 or not DoesEntityExist(ped) or #(GetEntityCoords(ped) - origin) > FAR then
                    clear(serverId)
                elseif ped ~= entry.ped or broken(entry, ped) then
                    request(serverId)
                else
                    visible(entry, ped)
                end
            end
        end
        local players = GetActivePlayers()
        for i = 1, #players do
            local player = players[i]
            local serverId = GetPlayerServerId(player)
            marks[serverId] = tick
            local want = known[serverId]
            if want == nil then
                want = read(serverId)
                known[serverId] = want
            end
            if want and not shown[serverId] and not queued[serverId] then
                local ped = GetPlayerPed(player)
                if ped ~= 0 and #(GetEntityCoords(ped) - origin) <= NEAR then
                    request(serverId)
                end
            end
        end
        for serverId in pairs(known) do
            if marks[serverId] ~= tick then
                known[serverId] = nil
                marks[serverId] = nil
                if shown[serverId] then
                    clear(serverId)
                end
            end
        end
    end
end)

local function refreshSelf()
    local serverId = GetPlayerServerId(PlayerId())
    if known[serverId] ~= nil then
        request(serverId)
    end
end

AddEventHandler(Config.EventRoute.skinLoaded, refreshSelf)
AddEventHandler(Config.EventRoute.playerSpawned, refreshSelf)

local function setHere(show)
    hiddenHere = not show
    for _, entry in pairs(shown) do
        entry.visible = nil
        if DoesEntityExist(entry.ped) then
            visible(entry, entry.ped)
        end
    end
end

exports("setVisible", function(state)
    setHere(state ~= false)
end)

exports("toggle", function(value)
    if value == nil then
        setHere(hiddenHere)
    else
        setHere(value == true)
    end
end)

exports("isVisible", function()
    return not hiddenHere
end)

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end
    for serverId in pairs(shown) do
        clear(serverId)
    end
end)
