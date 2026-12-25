local Window, Places = MarketWindow, MarketPlaces
local L <const> = Config.Locale
local book <const> = MarketBook.new(Config)

local notice <const> = RavenNotice.new(L, function(value)
    return Window.money(value)
end)

--@ The player as far as the client knows, only to show the right places. gangs is nil while there is no gang system
local who = {}
local blocked = {}
--@ The place the player asked for. The answer of the server belongs to it
local asked = nil

--@ The types of gangs the places ask for
local types <const> = {}
for _, place in ipairs(book.list) do
    for name in pairs(place.types or {}) do
        types[#types + 1] = name
    end
end

RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
RavenPoints.whileDead = Config.UseWhileDead == true

--@ why is a key of config.locale.lua or a text from a hook
local function tell(why, kind)
    if type(L[why]) == "string" then
        Config.Hooks.Notify(L[why], kind, why)
    elseif why then
        Config.Hooks.Notify(why, kind)
    end
end

RegisterNetEvent("raven_market:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

---@return boolean
local function free(place)
    if next(blocked) then
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen", place.name, place.popup)
    if not allowed then
        tell(why or "refused", "error")
    end
    return allowed
end

---@param place table|nil of the book
---@return boolean asked
local function ask(place)
    if not place or Window.at() or not free(place) then
        return false
    end
    asked = place
    TriggerServerEvent("raven_market:open", place.index)
    return true
end

--@ Whether a place is there for this player
local function sees(place)
    if place.popup ~= "shop" and (not who.gangs or #who.gangs == 0 and not Places.alone(place)) then
        return false
    end
    return Places.refuses(place, who) == nil
end

local function readJob(job)
    job = Config.FrameworkJob(job)
    who.job, who.grade, who.duty = job and job.name, job and job.grade, job ~= nil and job.onDuty ~= false
end

local function readGangs()
    who.gangs = book.gangs() and Config.GangsHere(types) or nil
end

local function blipOf(place)
    local look = place.blip
    if type(look) ~= "table" then
        return nil
    end
    return { enable = look.enable ~= false, sprite = look.sprite, color = look.color, scale = look.scale, name = look.name or place.label or L.ui[place.popup] }
end

--@ The heading of a point turns its prop and ped
local function turned(look, heading)
    if type(look) ~= "table" or not look.model then
        return nil
    end
    local out = {}
    for key, value in pairs(look) do
        out[key] = value
    end
    out.heading = heading or look.heading
    return out
end

local function build()
    RavenPoints.clear()
    for _, place in ipairs(book.list) do
        for i, coords in ipairs(place.points) do
            RavenPoints.add({
                key = place.name, index = i, coords = vector3(coords.x, coords.y, coords.z), radius = place.radius, marker = place.marker, blip = blipOf(place), title = place.title,
                object = turned(place.object, coords.w), ped = turned(place.ped, coords.w), vehicle = false, text = place.text or L["press_" .. place.popup]:format(place.key),
                canSee = function()
                    return sees(place)
                end,
                onExit = function()
                    if Window.at() == place then
                        Window.close()
                    end
                end,
            })
        end
    end
    RavenPoints.refreshBlips()
end

--@ One key for each letter the places use, so the player can change them in the game settings
local keys = {}
for _, place in ipairs(book.list) do
    if not keys[place.key] then
        keys[place.key] = true
        local first <const> = place.key == tostring(Config.Interact.key):upper()
        RavenPoints.input(first and Config.Interact.command or ("%s_%s"):format(Config.Interact.command, place.key:lower()), L.open_key, place.key, function(active)
            local found = book.byName[active.key]
            if found and found.key == place.key then
                ask(found)
            end
        end)
    end
end

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    readJob(data and data.job)
    readGangs()
    build()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(job)
    readJob(job)
    RavenPoints.refreshBlips()
end)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    who = {}
    Window.close()
end)

for _, name in ipairs({ "itemAdded", "itemRemoved" }) do
    AddEventHandler(Config.EventRoute[name], Window.bag)
end

for _, name in ipairs({ "weaponAdded", "weaponRemoved", "setMaxWeight" }) do
    RegisterNetEvent(Config.EventRoute[name], Window.bag)
end

if book.gangs() then
    AddEventHandler(Config.EventRoute.gang, function()
        readGangs()
        RavenPoints.refreshBlips()
    end)
    --@ The gang system started later or stopped
    for _, name in ipairs({ "onClientResourceStart", "onClientResourceStop" }) do
        AddEventHandler(name, function(resource)
            if resource == "raven_gangsystem" then
                SetTimeout(1000, function()
                    readGangs()
                    RavenPoints.refreshBlips()
                end)
            end
        end)
    end
end

RegisterNetEvent("raven_market:window", function(index, data)
    local place, wanted = book.places[index], asked
    asked = nil
    --@ A script can have closed it for the player before the server answered, or they walked on
    if not place or not free(place) then
        return TriggerServerEvent("raven_market:close")
    end
    if wanted == place then
        local active = RavenPoints.active()
        if not active or active.key ~= place.name then
            return TriggerServerEvent("raven_market:close")
        end
    end
    Window.show(place, data)
end)

RegisterNetEvent("raven_market:denied", function()
    asked = nil
end)

RegisterNetEvent("raven_market:money", function(cash, bank)
    Window.balances(cash, bank)
end)

RegisterNetEvent("raven_market:gangs", function(rows, gang, page)
    Window.gangs(rows, gang, page)
end)

RegisterNetEvent("raven_market:answer", function(request, ok, ...)
    Window.answer(request, ok, ...)
end)

RegisterNetEvent("raven_market:shut", function()
    Window.close()
end)

Window.book = book
Window.job = function()
    return { name = who.job, grade = who.grade }
end
Window.read = notice.read
Window.closed = function()
    TriggerServerEvent("raven_market:close")
end

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        readJob()
        readGangs()
        build()
    end
end)

--@ Opens the popup of a place of config.places.lua. The player has to stand there, the server looks. From anywhere it is the export of
--@ the server
---@param place string
---@return boolean asked The server has to say yes as well
exports("open", function(place)
    return ask(book.byName[place])
end)

---@return boolean closed
exports("close", function()
    return Window.close()
end)

---@return string|false place
exports("isOpen", function()
    local place = Window.at()
    return place and place.name or false
end)

--@ The places the player can see now
---@return table[] places { { name, popup, label, points }, ... }
exports("getPlaces", function()
    local out = {}
    for _, place in ipairs(book.list) do
        if sees(place) then
            out[#out + 1] = { name = place.name, popup = place.popup, label = place.label, points = place.points }
        end
    end
    return out
end)

--@ true keeps the popups closed while the player is handcuffed or in a game of yours. They open again when every script that closed
--@ them gave them back or stopped
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
    if next(blocked) then
        Window.close()
    end
end)

AddEventHandler("onResourceStop", function(name)
    blocked[name] = nil
end)
