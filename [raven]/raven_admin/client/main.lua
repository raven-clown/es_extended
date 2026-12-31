AdminClient = {}
local Client = AdminClient
local Hooks = RavenHooks
local notice = RavenNotice.new(Locale)

local open = false
--@ Counts the characters, so an answer for the one before opens nothing
local visit = 0

function Client.isOpen()
    return open
end

local function close()
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = "close" })
    Hooks.run("Closed")
end

local function show()
    if open or not Hooks.allow("CanOpen") then
        return
    end
    local mine = visit
    Config.FrameworkAsk("raven_admin:call", function(res)
        if open or mine ~= visit or type(res) ~= "table" or not res.ok then
            return
        end
        open = true
        SetNuiFocus(true, true)
        AdminTools.reset(res.tools or {})
        SendNUIMessage({ action = "open", data = AdminView.open(res, GetPlayerServerId(PlayerId())), locale = Locale.UI, look = Config.Look })
        Hooks.run("Opened")
    end, "open", { version = AdminView.version() })
end

Config.FrameworkKey(Config.Command, Locale.KeyLabel, Config.Key, show)

function Client.call(name, payload, cb)
    Config.FrameworkAsk("raven_admin:call", function(res)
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

before.clothes = before.spectate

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
    if AdminControl.spectating() then
        AdminControl.leave()
    end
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
    local home = AdminControl.home()
    local c = home or GetEntityCoords(ped)
    return { ok = true, text = ("vector4(%.2f, %.2f, %.2f, %.2f)"):format(c.x, c.y, c.z, home and home.w or GetEntityHeading(ped)) }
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
    local mine = visit
    Client.call(data.name, payload, function(res)
        if mine ~= visit then
            --@ The server already counts this player as watching
            if data.name == "spectate" and res.ok then
                Client.call("spectateEnd", {}, function() end)
            end
            return cb({ ok = false, error = "closed" })
        end
        if res.ok and after[data.name] then
            after[data.name](payload, res)
        end
        cb(res)
    end)
end)

--@ The tool list and banner show without the panel, so the colours are sent as soon as the page is there
RegisterNUICallback("ready", function(_, cb)
    cb({ ok = true })
    SendNUIMessage({ action = "look", look = Config.Look })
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

RegisterNetEvent("raven_admin:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

RegisterNetEvent("raven_admin:report", function(kind, id, name, player)
    if kind == AdminWire.REPORT.new then
        Config.Hooks.Notify(notice.read(notice.pack("ReportNew", "info", id, name, player)))
    end
    SendNUIMessage({ action = "report", kind = AdminWire.REPORT_NAMES[kind], id = id })
end)

RegisterNetEvent("raven_admin:flag", function(row)
    SendNUIMessage({ action = "flag", row = AdminWire.flag.unpack(row) })
end)

--@ by is false for the server itself. The rest is a text, or the number of one with its values
RegisterNetEvent("raven_admin:announce", function(by, ...)
    local text = notice.read(...)
    if not text then
        return
    end
    local own = not by
    by = by or Config.Restarts and Config.Restarts.By or "Server"
    local seconds = Config.AnnounceSeconds
    if Hooks.ask("Announce", false, text, by, seconds, own) ~= true then
        SendNUIMessage({ action = "announce", text = text, by = by, seconds = seconds })
    end
end)

RegisterNetEvent("raven_admin:role", function()
    if open then
        close()
    end
    AdminControl.stop()
end)

RegisterNetEvent(Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    visit = visit + 1
    if open then
        close()
    end
    AdminControl.leave()
end)

RegisterNetEvent("raven_admin:tools", function(list)
    AdminTools.reset(type(list) == "table" and list or {})
end)

AddEventHandler("onResourceStop", function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end
    if open then
        SetNuiFocus(false, false)
    end
    AdminControl.leave()
end)
