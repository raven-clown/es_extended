--@ Opens the window, holds the table, and what other scripts on the client can use

local Here, Screen, Keys, Window = BattleHere, BattleScreen, BattleKeys, BattleWindow
local L <const> = Config.Locale

local open <const> = type(Config.Open) == "table" and Config.Open or {}
local notice <const> = RavenNotice.new(L)

RegisterNetEvent("raven_battleworld:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

if type(open.command) == "string" and open.command ~= "" then
    RegisterCommand(open.command, function()
        Window.open()
    end, false)
    TriggerEvent("chat:addSuggestion", "/" .. open.command, L.key_open)
end

if type(open.key) == "string" then
    RegisterCommand("raven_battle_open", function()
        if not IsPauseMenuActive() then
            Window.open()
        end
    end, false)
    RegisterKeyMapping("raven_battle_open", L.key_open, "keyboard", open.key)
end

if type(open.points) == "table" and #open.points > 0 then
    RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
    RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
    for i, point in ipairs(open.points) do
        RavenPoints.add({
            key = "open", index = i, coords = point.coords, radius = point.radius, text = L.point, ped = point.ped, object = point.object, marker = point.marker, title = point.title, blip = point.blip,
        })
    end
    RavenPoints.refreshBlips()
    Keys.on("use", function(down)
        local point = down and not Here.match() and RavenPoints.active()
        if point and point.key == "open" then
            Window.open()
        end
    end)
end

if Screen.features.table then
    local held = false
    local function hold(on)
        if on == held then
            return
        end
        held = on
        --@ Whoever watches from outside has the numbers already
        if Here.match() then
            Window.ask("table", on)
        end
        Screen.send("table", on)
        if on then
            CreateThread(function()
                while held do
                    --@ The weapon wheel is on the same key
                    DisableControlAction(0, 37, true)
                    if IsPauseMenuActive() then
                        hold(false)
                    end
                    Wait(0)
                end
            end)
        end
    end
    Keys.on("table", function(down)
        hold(down and (Here.match() or Here.stands()) ~= nil)
    end)
    local function let(what)
        if what == "leave" then
            hold(false)
        end
    end
    Here.listen(let)
    Here.sit(let)
end

--@ What other resources have on the same places of the screen and on the same keys
local function alone(on)
    Config.Gang.hideBanner(on)
    if Screen.features.table then
        Config.Bag.rowKey(not on)
    end
end

local function cover(what)
    if what == "enter" then
        Window.close()
        alone(true)
    elseif what == "leave" then
        alone(false)
    end
end
Here.listen(cover)
Here.look(cover)
Here.sit(cover)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    Window.close()
    Here.leave()
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() then
        if Window.isOpen() then
            SetNuiFocus(false, false)
        end
        if Here.match() or Here.seen() or Here.stands() then
            alone(false)
        end
    end
end)

exports("isInMatch", function()
    return Here.match() ~= nil
end)

---@return table|nil { code, side, arena, size, need, round, scoreA, scoreB, fighting }
exports("getMatch", function()
    local match = Here.match()
    return match and {
        code = match.code, side = match.side, arena = Here.arena().name, size = match.size, need = match.need, round = match.round, scoreA = match.scoreA, scoreB = match.scoreB,
        fighting = Here.fighting(),
    } or nil
end)

---@return string|nil code of the match the player watches in council mode
exports("getCouncil", function()
    local match = Here.seen()
    return match and match.code or nil
end)

---@return string|nil code of the match the player watches from outside
exports("getSpectated", function()
    local match = Here.stands()
    return match and match.code or nil
end)

--@ Asks the server to let the player watch a match, and to stop
---@param code string
exports("spectate", function(code)
    if type(code) == "string" then
        Window.ask("sit", code)
    end
end)

exports("stopSpectating", function()
    if Here.stands() then
        Window.ask("rise")
    end
end)

---@param view string|nil "rooms", "challenge" for leaders of a gang, "schedule", "ranking", "history" or "person" for the own page
---@return boolean asked the server has the last word
exports("open", function(view)
    return Window.open(view)
end)

exports("close", function()
    Window.close()
end)

---@param look string "theme" or "slant"
---@return boolean ok
exports("setLook", function(look)
    return Screen.setLook(look)
end)
