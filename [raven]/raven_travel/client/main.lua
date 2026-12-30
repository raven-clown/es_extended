local Window, Journey = TravelWindow, TravelJourney
local L <const> = Config.Locale
local book <const> = Window.book

local notice <const> = RavenNotice.new(L, Config.FrameworkLabel)
local blocked, asking = {}, false

RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText

--@ why is a key of config.locale.lua or a text from a hook
local function tell(why, kind)
    if type(L[why]) == "string" then
        Config.Hooks.Notify(L[why], kind, why)
    elseif why then
        Config.Hooks.Notify(why, kind)
    end
end

---@return table|nil point of the book the player stands at
local function standing()
    local active = RavenPoints.active()
    for _, point in ipairs(active and book.points or {}) do
        if point.name == active.key then
            return point
        end
    end
    return nil
end

---@return boolean asked
local function open()
    if asking or Window.isOpen() or Journey.of() or next(blocked) or not Config.FrameworkLoaded() then
        return false
    end
    local point = standing()
    local allowed, why = RavenHooks.allow("CanOpen", point and point.name)
    if not allowed then
        tell(why or "refused", "error")
        return false
    end
    asking = true
    Window.ask(function(ok, first, second)
        asking = false
        if not ok then
            return first and Config.Hooks.Notify(first, second or "error")
        end
        local at = book.points[first]
        --@ They walked on while the server answered
        if next(blocked) or Journey.of() or not Config.FrameworkLoaded() or at and standing() ~= at then
            return
        end
        Window.show(at, second)
    end, "look")
    return true
end

--@ The heading of a place turns its prop and ped
local function turned(look, spot)
    if type(look) ~= "table" or not look.model then
        return nil
    end
    local out = {}
    for key, value in pairs(look) do
        out[key] = value
    end
    local ok, heading = pcall(function()
        return spot.w
    end)
    out.heading = ok and heading or look.heading
    return out
end

local function blipOf(point)
    local look = point.blip
    if type(look) ~= "table" then
        return nil
    end
    return { enable = look.enable ~= false, sprite = look.sprite, color = look.color, scale = look.scale, name = look.name or L.open_key }
end

local function build()
    RavenPoints.clear()
    for _, point in ipairs(book.points) do
        for i, spot in ipairs(point.points) do
            RavenPoints.add({
                key = point.name, index = i, coords = vector3(spot.x, spot.y, spot.z), radius = point.radius, marker = point.marker, blip = blipOf(point), title = point.title,
                object = turned(point.object, spot), ped = turned(point.ped, spot), text = point.text or L.press:format(point.key),
                onExit = function()
                    if Window.at() == point then
                        Window.close()
                    end
                end,
            })
        end
    end
    RavenPoints.refreshBlips()
end

--@ One key for each letter the points use, so the player can change them in the game settings
local keys = {}
for _, point in ipairs(book.points) do
    if not keys[point.key] then
        keys[point.key] = true
        local first <const> = point.key == tostring(Config.Interact.key):upper()
        RavenPoints.input(first and Config.Interact.command or ("%s_%s"):format(Config.Interact.command, point.key:lower()), L.open_key, point.key, function()
            local at = standing()
            if at and at.key == point.key then
                open()
            end
        end)
    end
end

---@return boolean asked
local function stop()
    if not Journey.counts() then
        return false
    end
    Window.ask(function() end, "stop")
    return true
end

local way <const> = type(Config.Stop) == "table" and Config.Stop or {}
if book.features.countdown and type(way.command) == "string" and way.command ~= "" then
    RegisterCommand(way.command, stop, false)
    RegisterKeyMapping(way.command, L.stop_key, "keyboard", tostring(way.key or ""))
end

RegisterNetEvent(Config.EventRoute.playerLoaded, build)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    Window.close()
    Journey.over()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        build()
    end
end)

RegisterNetEvent("raven_travel:open", open)
RegisterNetEvent("raven_travel:trip", Journey.start)
RegisterNetEvent("raven_travel:leave", Journey.leave)
RegisterNetEvent("raven_travel:there", Journey.there)

RegisterNetEvent("raven_travel:over", function(...)
    Journey.over()
    if select("#", ...) > 0 then
        Config.Hooks.Notify(notice.read(...))
    end
end)

RegisterNetEvent("raven_travel:answer", function(request, ok, ...)
    Window.answer(request, ok, ...)
end)

RegisterNetEvent("raven_travel:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

Window.read = notice.read

--@ Opens the window. The player has to stand at a point, or anywhere is on in config.features.lua. The export of the server opens it
--@ wherever they are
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

---@return boolean true when the window can be opened away from the points
exports("isAnywhere", function()
    return book.features.anywhere ~= false
end)

---@return string|nil name of the destination the player is on the way to
exports("getJourney", function()
    return Journey.of()
end)

--@ Ends the countdown
---@return boolean asked
exports("stop", stop)

--@ true keeps the window closed while the player is in a game of yours. It opens again when every script that closed it gave it back or
--@ stopped. To keep them from travelling at all use the export of the server
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
    if next(blocked) then
        Window.close()
    end
end)

AddEventHandler("onResourceStop", function(name)
    blocked[name] = nil
end)
