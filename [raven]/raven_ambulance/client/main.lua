--@ Listens to the framework, puts up the desks, and what other scripts on the client can use

local Down, Menu = MedicDownClient, MedicMenu
local L <const> = Config.Locale

local book <const> = MedicBook.new(Config)
local notice <const> = RavenNotice.new(L, function(value)
    return type(value) == "string" and Config.FrameworkItemLabel(value) or value
end)

RegisterNetEvent("raven_ambulance:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

if book.features.desk then
    RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
    RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
    local desk <const> = book.settings.desk
    for i, point in ipairs(desk.points) do
        RavenPoints.add({ key = "desk", index = i, coords = vector3(point.x, point.y, point.z), radius = point.radius, text = L.desk_text:format(desk.price) })
    end
    RavenPoints.input("raven_ambulance_desk", L.work_desk, (Config.Desk or {}).key or "E", function(active)
        if active.key == "desk" and not Down.is() then
            TriggerServerEvent("raven_ambulance:desk")
        end
    end)
end

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    Menu.job(Config.FrameworkJob(data and data.job))
end)

RegisterNetEvent(Config.EventRoute.setJob, function(job)
    Menu.job(Config.FrameworkJob(job))
end)

--@ Also comes after every getting up, asking once more costs nothing
AddEventHandler(Config.EventRoute.playerSpawned, function()
    SetTimeout(500, Down.spawned)
end)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    Down.logout()
    Menu.job(nil)
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        Menu.job(Config.FrameworkJob())
        Down.spawned()
    end
end)

exports("isDown", function()
    return Down.is()
end)

--@ Opens the menu of the medics, false when the player is not one on duty
exports("openMenu", function()
    return Menu.open()
end)

--@ The notifications a medic can get here, for the page of a phone that turns them off
---@return string[] "down" somebody calls the medics, "queue" the queue asks them
exports("getNotices", function()
    local out, features = {}, book.features
    if features.call then
        out[1] = "down"
    end
    if features.dispatch and features.dispatch.queue then
        out[#out + 1] = "queue"
    end
    return out
end)

--@ Opens the window of the medics, or closes it when it is open
---@return boolean opened
exports("openDispatch", function()
    return MedicWindow.open()
end)
