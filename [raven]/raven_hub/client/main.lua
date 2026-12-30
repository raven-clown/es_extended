local Window, Buttons = HubWindow, HubButtons
local L <const> = Config.Locale

local blocked, asking = {}, false

local function tell(why)
    Config.Hooks.Notify(type(L[why]) == "string" and L[why] or why, "error", type(L[why]) == "string" and why or nil)
end

---@param at string|nil the page to begin with
---@return boolean asked
local function open(at)
    at = type(at) == "string" and at or nil
    if Window.isOpen() then
        if at then
            Window.turn(at)
        end
        return at ~= nil
    elseif asking or next(blocked) or not Config.FrameworkLoaded() or IsPauseMenuActive() then
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen")
    if not allowed then
        tell(why or "refused")
        return false
    end
    asking = true
    Window.ask(function(page)
        asking = false
        if not page then
            return tell("no_answer")
        elseif not next(blocked) and Config.FrameworkLoaded() and not IsPauseMenuActive() then
            Window.show(page, at)
        end
    end)
    return true
end

local way <const> = type(Config.Open) == "table" and Config.Open or {}
if type(way.command) == "string" and way.command ~= "" then
    RegisterCommand(way.command, function()
        if not Window.close() then
            open()
        end
    end, false)
    if type(way.key) == "string" and way.key ~= "" then
        RegisterKeyMapping(way.command, L.open_key, "keyboard", way.key)
    end
end

RegisterNetEvent("raven_hub:open", open)
RegisterNetEvent("raven_hub:close", function()
    Window.close()
end)
RegisterNetEvent("raven_hub:answer", Window.answer)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    Window.close()
end)
RegisterNetEvent(Config.EventRoute.setJob, Window.refresh)

AddEventHandler("onClientResourceStart", Window.refresh)
AddEventHandler("onClientResourceStop", function(name)
    blocked[name] = nil
    Buttons.remove(nil, name)
    Window.refresh()
end)

--@ Opens the window, or turns to a page when it is open
---@param page string|nil "home", "news", "report", "settings" or the name of a page of config.buttons.lua
---@return boolean asked The server has to answer first
exports("open", open)

---@return boolean closed
exports("close", function()
    return Window.close()
end)

---@return boolean
exports("isOpen", function()
    return Window.isOpen()
end)

--@ Adds a button to a page. It is gone when your script stops, so add it when it starts and when raven_hub starts
---@param page string the name of a page of config.buttons.lua
---@param button table as in config.buttons.lua: { name, label, text, icon, jobs, export = "open" }. resource is your script when it is left out
---@return boolean added
---@return string|nil why it was not
exports("addButton", function(page, button)
    local ok, why = Buttons.add(page, button, GetInvokingResource() or GetCurrentResourceName())
    if ok then
        Window.refresh()
    end
    return ok, why
end)

---@param name string the name of a button your script added
---@return boolean removed
exports("removeButton", function(name)
    local removed = type(name) == "string" and Buttons.remove(name, GetInvokingResource() or GetCurrentResourceName())
    if removed then
        Window.refresh()
    end
    return removed
end)

--@ true keeps the window closed while the player is in a game of yours. It opens again when every script that closed it gave it back or
--@ stopped
---@param value boolean
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
    if next(blocked) then
        Window.close()
    end
end)
