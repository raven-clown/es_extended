MedicMenu = {}

--@ The menu of medics, the bar while they work, and the calls on their map

local Menu, Down, Wire = MedicMenu, MedicDownClient, MedicWire
local L <const> = Config.Locale

local book <const> = MedicBook.new(Config)
local features <const>, settings <const> = book.features, book.settings
local look <const> = type(Config.Menu) == "table" and Config.Menu or {}

local medic = false
local working = nil
--@ { [kind of call] = { [case] = blip } }
local blips = {}

local function tell(key, ...)
    Config.Hooks.Notify(select("#", ...) > 0 and L[key]:format(...) or L[key], "error", key)
end

--@ The nearest player who fits. down is true, false or nil for everybody. Only for asking, the server looks again
---@return integer|nil serverId
local function nearest(meters, down)
    local own, me = GetEntityCoords(PlayerPedId()), PlayerId()
    local best, bestGap = nil, meters
    for _, player in ipairs(GetActivePlayers()) do
        local ped = player ~= me and GetPlayerPed(player) or 0
        if ped ~= 0 then
            local gap, id = #(GetEntityCoords(ped) - own), GetPlayerServerId(player)
            local lies = Player(id).state.isDead == true
            if gap <= bestGap and (down == nil or lies == down) then
                best, bestGap = id, gap
            end
        end
    end
    return best
end

--@ Players around who are down, for the number next to a group revive
local function around(meters)
    local own, me, count = GetEntityCoords(PlayerPedId()), PlayerId(), 0
    for _, player in ipairs(GetActivePlayers()) do
        local ped = player ~= me and GetPlayerPed(player) or 0
        if ped ~= 0 and #(GetEntityCoords(ped) - own) <= meters and Player(GetPlayerServerId(player)).state.isDead == true then
            count = count + 1
        end
    end
    return count
end

local function ask(name, target, extra)
    TriggerServerEvent("raven_ambulance:do", Wire.DOES[name], target, extra)
end

local function open(name, title, elements, submit)
    if not Config.FrameworkMenu("medic_" .. name, { title = title, align = look.align or "top-right", elements = elements }, submit) then
        tell("no_menu")
    end
end

local function closeAll()
    for _, name in ipairs({ "card", "price", "gather", "main" }) do
        if Config.FrameworkMenuOpen("medic_" .. name) then
            Config.FrameworkMenuClose("medic_" .. name)
        end
    end
end

local function money(amount)
    local text, rest = tostring(math.floor(amount)), nil
    repeat
        text, rest = text:gsub("^(%-?%d+)(%d%d%d)", "%1,%2")
    until rest == 0
    return Config.Currency .. text
end

local function onNearest(name, meters, down, extra)
    local id = nearest(meters + settings.slack, down)
    if not id then
        tell("nobody")
        return
    end
    ask(name, id, extra)
end

--@ With a price for each zone there is only that one, and the prices that can always be chosen. 0 is the price of the zone, the server
--@ looks where the patient is
local function prices()
    local rows = {}
    if features.zones then
        local at = GetEntityCoords(PlayerPedId())
        local zone = settings.zones[MedicZones.at(settings.zones, at.x, at.y) or 0] or settings.prices[1]
        rows[1] = { label = zone.label, right = money(zone.price), rightStyle = "strong", value = 0 }
    end
    for i, entry in ipairs(settings.prices) do
        if not features.zones or entry.always then
            rows[#rows + 1] = { label = entry.label, right = money(entry.price), rightStyle = "strong", value = i }
        end
    end
    open("price", L.menu_price, rows, function(value)
        closeAll()
        onNearest("revive", settings.treatments.revive.distance, true, value)
    end)
end

local function distances()
    local rows = {}
    for i, meters in ipairs(settings.gather.distances) do
        rows[i] = { label = L.menu_meters:format(math.floor(meters)), value = i }
    end
    open("gather", L.menu_gather, rows, function(value, menu)
        menu.close()
        ask("gather", nil, value)
    end)
end

--@ What a medic has of an item, as text next to the entry
local function stock(rule)
    if not rule.item then
        return nil
    end
    local count = Config.FrameworkCount(rule.item)
    return count > 0 and ("%s %d"):format(Config.FrameworkItemLabel(rule.item), count) or L.menu_none
end

local RUN <const> = {
    dispatch = function()
        closeAll()
        MedicWindow.open()
    end,
    card = function()
        onNearest("card", settings.reach.card, nil)
    end,
    revive = prices,
    group = function()
        closeAll()
        ask("group")
    end,
    heal = function()
        closeAll()
        onNearest("heal", settings.treatments.heal.distance, false)
    end,
    saline = function()
        closeAll()
        onNearest("saline", settings.treatments.saline.distance, nil)
    end,
    bill = function()
        closeAll()
        Config.Hooks.WriteBill()
    end,
    carry = function()
        closeAll()
        onNearest("carry", settings.reach.carry, true)
    end,
    drop = function()
        closeAll()
        ask("drop")
    end,
    gather = distances,
}

local function rows()
    local out = {}
    local function add(name, right)
        out[#out + 1] = { label = L["menu_" .. name], right = right, value = name }
    end
    if MedicWindow.on() then
        add("dispatch")
    end
    if features.card then
        add("card")
    end
    for _, name in ipairs({ "revive", "group", "heal", "saline" }) do
        if features[name] then
            local right = stock(settings.treatments[name])
            if name == "group" then
                right = tostring(around(settings.treatments.group.distance))
            end
            add(name, right)
        end
    end
    if features.bill and type(Config.Hooks.WriteBill) == "function" and RavenHooks.ask("CanBill", false) then
        add("bill")
    end
    if features.carry and GetResourceState("raven_hold") == "started" then
        add("carry")
        add("drop")
    end
    if features.gather then
        add("gather")
    end
    return out
end

---@return boolean opened
function Menu.open()
    if not medic or Down.is() or working then
        return false
    end
    if Config.FrameworkMenuOpen("medic_main") then
        closeAll()
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpenMenu")
    if not allowed then
        if why then
            Config.Hooks.Notify(L[why] or why, "error", L[why] and why or nil)
        end
        return false
    end
    open("main", L.menu_title, rows(), function(value)
        if RUN[value] then
            RUN[value]()
        end
    end)
    return true
end

function Menu.close()
    closeAll()
end

RegisterNetEvent("raven_ambulance:card", function(packed)
    local card, list = Wire.card.unpack(packed), {}
    local function add(key, value)
        if value ~= nil and value ~= "" then
            list[#list + 1] = { label = L[key], right = tostring(value) }
        end
    end
    add("card_name", card.name)
    add("card_job", card.job and (card.grade and card.grade ~= "" and ("%s, %s"):format(card.job, card.grade) or card.job))
    add("card_birth", card.birth)
    add("card_sex", card.sex == "m" and L.card_m or card.sex == "f" and L.card_f or card.sex)
    add("card_height", card.height and L.card_cm:format(math.floor(card.height)))
    open("card", L.card_title, list, function()
    end)
end)

--@ code is a number of Wire.DO, 0 for the desk, false when the server ended it
RegisterNetEvent("raven_ambulance:work", function(code, ms, target)
    if not code then
        if working then
            working.stopped = true
            RavenHooks.run("StopProgress")
        end
        return
    end
    local name = code == 0 and "desk" or Wire.DO[code]
    local rule = settings.treatments[name]
    local mine = { stopped = false }
    working = mine
    local id = target and GetPlayerFromServerId(target) or -1
    if id ~= -1 and id ~= PlayerId() then
        TaskTurnPedToFaceEntity(PlayerPedId(), GetPlayerPed(id), 400)
        Wait(math.min(400, ms))
        ms = math.max(0, ms - 400)
    end
    local done = Config.Hooks.Progress({ label = L["work_" .. name], duration = ms, anim = rule and rule.anim or nil, stopped = function()
        return mine.stopped
    end })
    if working == mine then
        working = nil
    end
    if not done and not mine.stopped then
        TriggerServerEvent("raven_ambulance:stop")
        tell("cancelled")
    end
end)

local function forget(kind, case)
    local blip = blips[kind][case]
    if blip and DoesBlipExist(blip) then
        RemoveBlip(blip)
    end
    blips[kind][case] = nil
end

RegisterNetEvent("raven_ambulance:call", function(case, code, name, x, y, z, quiet)
    local kind = Wire.CALLS[code]
    local rule = settings.calls[kind]
    if not rule then
        return
    end
    blips[kind] = blips[kind] or {}
    forget(kind, case)
    if rule.blip then
        local blip = AddBlipForCoord(x, y, z)
        SetBlipSprite(blip, rule.blip.sprite or 153)
        SetBlipColour(blip, rule.blip.color or 1)
        SetBlipScale(blip, (rule.blip.scale or 1.0) + 0.0)
        SetBlipAsShortRange(blip, false)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentSubstringPlayerName(L["blip_" .. kind])
        EndTextCommandSetBlipName(blip)
        blips[kind][case] = blip
        if kind ~= "medic" then
            SetTimeout(rule.seconds * 1000, function()
                if blips[kind][case] == blip then
                    forget(kind, case)
                end
            end)
        end
    end
    if quiet then
        return
    elseif kind == "medic" then
        Config.WorkNotices.call(L.call_medic:format(name), "call_medic")
    else
        Config.Hooks.Notify(L["call_" .. kind]:format(name), "info", "call_" .. kind)
    end
end)

--@ nil ends all of the medics, this one is not on duty any more
RegisterNetEvent("raven_ambulance:callEnd", function(case)
    if case then
        for kind in pairs(blips) do
            forget(kind, case)
        end
        return
    end
    for id in pairs(blips.medic or {}) do
        forget("medic", id)
    end
end)

function Menu.job(job)
    medic = job ~= nil and MedicSettings.isMedic(settings, job.name, job.grade, job.onDuty ~= false)
    if not medic then
        closeAll()
    end
    MedicWindow.job(medic)
end

local any = MedicWindow.on()
for _, name in ipairs({ "card", "revive", "group", "heal", "saline", "bill", "carry", "gather" }) do
    any = any or features[name] ~= false
end
if any and look.command then
    RegisterCommand(look.command, function()
        Menu.open()
    end, false)
    RegisterKeyMapping(look.command, L.key_menu, "keyboard", look.key or "")
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        for kind, list in pairs(blips) do
            for id in pairs(list) do
                forget(kind, id)
            end
        end
    end
end)

return Menu
