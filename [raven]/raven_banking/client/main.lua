local Window, Scan, Place, Things = BankWindow, BankScan, BankPlace, RavenThings
local L <const> = Config.Locale
local book <const> = BankBook.new(Config)
local STATE <const> = "raven_banking"

local notice <const> = RavenNotice.new(L, function(value)
    return Window.money(value)
end)

local job = nil
local built = false
local blocked = {}
--@ ATMs staff added in the game that are on the map already: { [index of the point] = point of RavenPoints }
local seen = {}
--@ A prop has its origin at its feet, a point is at the hips of a player
local FEET <const> = -1.0

RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
RavenPoints.entered = Config.Hooks.EnteredPoint
RavenPoints.exited = Config.Hooks.ExitedPoint
RavenPoints.whileDead = Config.UseWhileDead == true

RavenPoints.spawned = function(...)
    RavenHooks.run("PropSpawned", ...)
end

RavenPoints.removed = function(...)
    RavenHooks.run("PropRemoved", ...)
end

--@ why is a key of config.locale.lua or a text from a hook
local function tell(why, kind)
    if type(L[why]) == "string" then
        Config.Hooks.Notify(L[why], kind, why)
    elseif why then
        Config.Hooks.Notify(why, kind)
    end
end

RegisterNetEvent("raven_banking:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

--@ The heading of a point turns its prop and ped
local function turned(look, point)
    if type(look) ~= "table" or not look.model then
        return nil
    end
    local out = {}
    for key, value in pairs(look) do
        out[key] = value
    end
    out.heading = point.heading or look.heading
    return out
end

--@ The prop of an ATM staff placed, or the one of config.places.lua
local function objectOf(place, point)
    if point.model then
        return { model = point.model, heading = point.heading, offset = FEET }
    end
    return point.index < BankBook.LOOSE and turned(place.object, point) or nil
end

local function blipOf(place)
    local look = place.blip
    if type(look) ~= "table" then
        return nil
    end
    return { enable = look.enable ~= false, sprite = look.sprite, color = look.color, scale = look.scale, name = look.name or place.label }
end

local function add(place, point)
    return RavenPoints.add({
        key = place.name, index = point.index, coords = vector3(point.coords.x, point.coords.y, point.coords.z), radius = point.radius,
        marker = place.marker, blip = blipOf(place), title = place.title, object = objectOf(place, point), ped = turned(place.ped, point),
        vehicle = false, text = place.text or L["press_" .. place.channel.screen],
        canSee = function()
            return not Place.busy() and Things.jobOk(place.jobs, job and job.name, job and job.grade)
        end,
        onExit = function()
            if not Window.free() then
                Window.close()
            end
        end,
    })
end

--@ Adds what is new and takes away what is gone
local function addFound(rows)
    local there = {}
    for _, row in ipairs(type(rows) == "table" and rows or {}) do
        local place, index = book.places[row[1]], BankBook.FOUND + row[2]
        if place then
            there[index] = true
            local point = place.at[index] or book.found(place.name, row[2], row[3], row[4], row[5], row[6], row[7])
            if built and not seen[index] then
                seen[index] = add(place, point)
            end
        end
    end
    for _, place in ipairs(book.places) do
        for i = #place.points, 1, -1 do
            local index = place.points[i].index
            if index >= BankBook.FOUND and not there[index] then
                book.lost(place.name, index)
                if seen[index] then
                    RavenPoints.remove(seen[index])
                    seen[index] = nil
                end
            end
        end
    end
end

local function build()
    RavenPoints.clear()
    seen, built = {}, true
    addFound(GlobalState[STATE])
    for _, place in ipairs(book.places) do
        for _, point in ipairs(book.stands(place) and place.points or {}) do
            if point.index < BankBook.FOUND then
                add(place, point)
            end
        end
    end
    RavenPoints.refreshBlips()
end

AddStateBagChangeHandler(STATE, "global", function(_, _, value)
    addFound(value)
    if built then
        RavenPoints.refreshBlips()
    end
end)

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    job = Config.FrameworkJob(data and data.job)
    build()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(newJob)
    job = Config.FrameworkJob(newJob)
    RavenPoints.refreshBlips()
end)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    Window.close()
end)

local function ask(point)
    if next(blocked) or Window.shown() or Place.busy() then
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen", point.key)
    if not allowed then
        tell(why or "refused", "error")
        return false
    end
    TriggerServerEvent("raven_banking:use", book.place(point.key).index, point.index)
    return true
end

RavenPoints.input(Config.Interact.command, L.open_key, Config.Interact.key, ask)

RegisterNetEvent("raven_banking:show", function(placeIndex, pointIndex, channelIndex, accounts, cash, invites, payee, approvals)
    local place, channel = book.places[placeIndex], book.channels[channelIndex]
    local point = RavenPoints.active()
    --@ The player may have walked on before the server answered
    if not channel or next(blocked) or place and (not point or point.key ~= place.name or point.index ~= pointIndex) then
        return TriggerServerEvent("raven_banking:leave")
    end
    Window.open(place, pointIndex, channel, accounts, cash, invites, payee, approvals)
end)

RegisterNetEvent("raven_banking:accounts", function(accounts, cash, invites, approvals)
    Window.accounts(accounts, cash, invites, approvals)
end)

RegisterNetEvent("raven_banking:answer", function(request, ok, ...)
    Window.answer(request, ok, ...)
end)

RegisterNetEvent("raven_banking:slips", function(rows)
    if next(blocked) or Place.busy() then
        return tell("refused", "error")
    end
    Window.slips(rows)
end)

RegisterNetEvent("raven_banking:close", function()
    Window.close()
end)

RegisterNetEvent("raven_banking:scan", function()
    Scan.send()
end)

RegisterNetEvent("raven_banking:place", function(placeIndex)
    local place = book.places[placeIndex]
    if place then
        Window.close()
        Place.start(place)
    end
end)

RegisterNetEvent("raven_banking:admin", function()
    if next(blocked) or Place.busy() then
        TriggerServerEvent("raven_banking:leave")
        return tell("refused", "error")
    end
    Window.admin()
end)

Window.book = book
Window.read = notice.read
Window.job = function()
    return job
end
Window.closed = function()
    TriggerServerEvent("raven_banking:leave")
end

Scan.start(book)
if Config.Strict == false then
    Scan.watch(book, function(place, coords)
        return add(place, { index = BankBook.LOOSE, coords = coords, radius = place.radius })
    end, RavenPoints.remove)
end

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        job = Config.FrameworkJob()
        build()
    end
end)

--@ Uses the ATM or counter the player stands at, like the key does
---@return boolean asked The server has to say yes as well
exports("open", function()
    local point = RavenPoints.active()
    return point ~= nil and ask(point)
end)

---@return boolean closed
exports("close", function()
    return Window.close()
end)

exports("isOpen", function()
    return Window.shown()
end)

--@ true keeps the bank closed while the player is handcuffed or in a game of yours. It opens again when every script that closed it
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
