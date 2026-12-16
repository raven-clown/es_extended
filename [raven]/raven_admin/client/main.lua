local ESX = exports.es_extended:getSharedObject()

AdminClient = { ESX = ESX }
local Client = AdminClient

local open = false

function Client.isOpen()
    return open
end

local function close()
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
end

local function show()
    if open then
        return
    end
    ESX.TriggerServerCallback("raven_admin:call", function(res)
        if type(res) ~= "table" or not res.ok then
            return
        end
        open = true
        SetNuiFocus(true, true)
        AdminTools.reset(res.tools or {})
        SendNUIMessage({ action = "open", data = res, locale = Locale.UI })
    end, "open", {})
end

RegisterCommand(Config.Command, show, false)
RegisterKeyMapping(Config.Command, Locale.KeyLabel, "keyboard", Config.Key)

function Client.call(name, payload, cb)
    ESX.TriggerServerCallback("raven_admin:call", function(res)
        cb(type(res) == "table" and res or { ok = false, error = "failed" })
    end, name, payload or {})
end

local function vehicleLabel(model)
    model = tonumber(model)
    if not model then
        return nil
    end
    local code = GetDisplayNameFromVehicleModel(model)
    if not code or code == "CARNOTFOUND" then
        return nil
    end
    local label = GetLabelText(code)
    if label and label ~= "NULL" then
        return label
    end
    return code
end

local before = {}
local after = {}

before.vehicle = function(p)
    if p.op == "spawn" then
        local model = type(p.model) == "string" and joaat(p.model:lower()) or 0
        if not IsModelInCdimage(model) or not IsModelAVehicle(model) then
            return "model"
        end
        return nil
    end
    if GetVehiclePedIsIn(PlayerPedId(), false) == 0 then
        return "no_vehicle"
    end
end

local CLASS_TYPES <const> = { [14] = "boat", [15] = "heli", [16] = "aircraft" }

before.grant = function(p)
    for _, line in ipairs(type(p.lines) == "table" and p.lines or {}) do
        if type(line) == "table" and line.kind == "vehicle" then
            local model = type(line.name) == "string" and joaat(line.name:lower()) or 0
            if not IsModelInCdimage(model) or not IsModelAVehicle(model) then
                return "model"
            end
            line.vtype = CLASS_TYPES[GetVehicleClassFromName(model)] or "car"
        end
    end
end

before.waypoint = function()
    if not IsWaypointActive() then
        return "no_marker"
    end
end

before.spectate = function()
    if AdminControl.spectating() then
        return "spectating"
    end
end

after.profile = function(_, res)
    if res.char and res.char.vehicles then
        for _, v in ipairs(res.char.vehicles) do
            v.label = vehicleLabel(v.model)
        end
    end
end

after.tool = function(p, res)
    AdminTools.reset(res.tools or {})
end

after.waypoint = function()
    CreateThread(AdminTools.waypoint)
end

after.vehicle = function(p)
    if p.op ~= "spawn" then
        AdminTools.vehicle(p.op)
    end
end

after.spectate = function(_, res)
    AdminControl.spectate(res.id, res.coords)
end

local LOCAL = {}

LOCAL.coords = function()
    local ped = PlayerPedId()
    local c = GetEntityCoords(ped)
    return { ok = true, text = ("vector4(%.2f, %.2f, %.2f, %.2f)"):format(c.x, c.y, c.z, GetEntityHeading(ped)) }
end

LOCAL.checkModel = function(p)
    local model = type(p.model) == "string" and joaat(p.model:lower()) or 0
    if not IsModelInCdimage(model) or not IsModelAVehicle(model) then
        return { ok = false, error = "model" }
    end
    return { ok = true, label = vehicleLabel(model) or p.model:lower() }
end

LOCAL.stopSpectate = function()
    AdminControl.stop()
    return { ok = true }
end

RegisterNUICallback("call", function(data, cb)
    if not open or type(data) ~= "table" or type(data.name) ~= "string" or data.name == "open" then
        return cb({ ok = false, error = "closed" })
    end
    local payload = type(data.payload) == "table" and data.payload or {}
    if LOCAL[data.name] then
        return cb(LOCAL[data.name](payload))
    end
    local stop = before[data.name] and before[data.name](payload)
    if stop then
        return cb({ ok = false, error = stop })
    end
    Client.call(data.name, payload, function(res)
        if res.ok and after[data.name] then
            after[data.name](payload, res)
        end
        cb(res)
    end)
end)

RegisterNUICallback("close", function(_, cb)
    cb({ ok = true })
    close()
end)

RegisterNetEvent("raven_admin:shot", function(license, mime, data, why)
    if not open then
        return
    end
    if type(data) ~= "string" then
        SendNUIMessage({ action = "shot", license = license, error = why or "failed" })
        return
    end
    SendNUIMessage({ action = "shot", license = license, src = "data:" .. tostring(mime) .. ";base64," .. AdminBase64.encode(data) })
end)

RegisterNetEvent("raven_admin:avatar", function(license, url)
    if open then
        SendNUIMessage({ action = "avatar", license = license, url = url })
    end
end)

RegisterNetEvent("raven_admin:warned", function(text)
    ESX.ShowNotification(Locale.Warned .. tostring(text))
end)

RegisterNetEvent("raven_admin:notify", function(text)
    if type(text) == "string" then
        ESX.ShowNotification(text)
    end
end)

RegisterNetEvent("raven_admin:report", function(data)
    if type(data) ~= "table" then
        return
    end
    if data.kind == "new" then
        ESX.ShowNotification(Locale.ReportNew:format(tostring(data.id), tostring(data.name), tostring(data.player)))
    end
    SendNUIMessage({ action = "report", kind = tostring(data.kind), id = tonumber(data.id) })
end)

RegisterNetEvent("raven_admin:flag", function(row)
    if type(row) == "table" then
        SendNUIMessage({ action = "flag", row = row })
    end
end)

RegisterNetEvent("raven_admin:received", function()
    ESX.ShowNotification(Locale.Received)
end)

RegisterNetEvent("raven_admin:announce", function(data)
    if type(data) == "table" then
        SendNUIMessage({ action = "announce", text = tostring(data.text), by = tostring(data.by or ""), seconds = tonumber(data.seconds) or 10 })
    end
end)

RegisterNetEvent("raven_admin:role", function()
    if open then
        close()
    end
end)

RegisterNetEvent("raven_admin:tools", function(list)
    AdminTools.reset(type(list) == "table" and list or {})
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == GetCurrentResourceName() and open then
        SetNuiFocus(false, false)
    end
end)
