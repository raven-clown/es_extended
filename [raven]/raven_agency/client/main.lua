--@ Listens to the framework, and what other scripts on the client can use

local Points, Invite, Window = AgencyPoints, AgencyInvite, AgencyWindow

local notice <const> = RavenNotice.new(Config.Locale)
local agencies <const> = AgencyBook.new(Config).settings.agencies

RegisterNetEvent("raven_agency:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

---@param raw table|nil what the event sent
local function job(raw)
    local now = Config.FrameworkJob(raw)
    Points.job(now)
    Window.agency(now.name and agencies[now.name] and now.name or nil)
end

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    Window.down(false)
    job(data and data.job)
end)

RegisterNetEvent(Config.EventRoute.setJob, function(raw)
    job(raw)
end)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    Points.job(nil)
    Window.agency(nil)
    Invite.gone()
end)

AddEventHandler(Config.EventRoute.playerDeath, function()
    Window.down(true)
end)

AddEventHandler(Config.EventRoute.playerSpawned, function()
    Window.down(false)
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        job()
    end
end)

--@ Opens the window, or closes it when it is open
---@param page string|nil "overview", "members", "pay" or "history"
---@return boolean opened
exports("open", function(page)
    return Window.open(page)
end)

exports("close", function()
    Window.close()
end)

---@return boolean
exports("isOpen", function()
    return Window.isOpen()
end)

--@ Coming on duty or leaving it, held to the same rules as the key at a point
exports("setDuty", function(on)
    TriggerServerEvent("raven_agency:duty", on == true)
end)
