local Window = RewardWindow
local L <const> = Config.Locale

local notice <const> = RavenNotice.new(L)
local blocked, asking = {}, false

--@ why is a key of config.locale.lua or a text from a hook
local function tell(why, kind)
    if type(L[why]) == "string" then
        Config.Hooks.Notify(L[why], kind, why)
    elseif why then
        Config.Hooks.Notify(why, kind)
    end
end

---@return boolean asked
local function open()
    if asking or Window.isOpen() or next(blocked) or not Config.FrameworkLoaded() then
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen")
    if not allowed then
        tell(why or "refused", "error")
        return false
    end
    asking = true
    Window.look(function(ok, page, text, kind)
        asking = false
        if ok and page and not next(blocked) and Config.FrameworkLoaded() then
            Window.show(page)
        elseif text then
            Config.Hooks.Notify(text, kind or "error")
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
    RegisterKeyMapping(way.command, L.open_key, "keyboard", tostring(way.key or ""))
end

RegisterNetEvent("raven_rewards:open", open)

RegisterNetEvent("raven_rewards:answer", function(request, ok, packed, ...)
    Window.answer(request, ok, packed, ...)
end)

RegisterNetEvent("raven_rewards:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    Window.close()
end)

Window.read = notice.read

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

--@ true keeps the window closed while the player is handcuffed or in a game of yours. It opens again when every script that closed it
--@ gave it back or stopped
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
    if next(blocked) then
        Window.close()
    end
end)

AddEventHandler("onResourceStop", function(name)
    blocked[name] = nil
end)
