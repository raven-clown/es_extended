--@ Listens to the framework, and what other scripts on the client can use

local Task, Menu, Orders = CouncilTask, CouncilMenu, CouncilOrdersMenu
local notice <const> = RavenNotice.new(Config.Locale)

RegisterNetEvent("raven_council:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

--@ Another job, or off duty: a menu that is open is for somebody who may
local function setJob(job)
    Orders.job(job)
    if not Orders.may("menu") and Orders.isOpen("main") or not Orders.may("see") and not Orders.may("give") and Orders.isOpen("service") then
        Orders.close()
    end
end

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    setJob(Config.FrameworkJob(data and data.job))
end)

RegisterNetEvent(Config.EventRoute.setJob, function(job)
    setJob(Config.FrameworkJob(job))
end)

AddEventHandler(Config.EventRoute.playerSpawned, Task.spawned)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    setJob(nil)
    Task.logout()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        setJob(Config.FrameworkJob())
        Task.spawned()
        TriggerServerEvent("raven_council:hello")
    end
end)

--@ Opens the menu of the council, or closes it when it is open
---@return boolean opened
exports("openMenu", function()
    return Menu.open()
end)

--@ Opens only community service, for example from a menu of the police
---@return boolean opened
exports("openService", function()
    return Menu.service()
end)

--@ Whether this player may give community service right now, to show a line for it or not
---@return boolean
exports("mayGive", function()
    return CouncilBook.new(Config).features.service ~= false and Orders.may("give")
end)

---@return table|nil { left, total, coords } of this player
exports("getService", function()
    return Task.get()
end)
