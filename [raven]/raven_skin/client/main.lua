local Window, Offer, Stage, Who = SkinWindow, SkinOffer, SkinStage, SkinWho
local L <const> = Config.Locale
local book <const> = SkinBook.new(Config)
Window.book = book

local notice <const> = RavenNotice.new(L, function(value)
    if type(value) == "string" then
        return L.ui.parts[value] or value
    end
    return Window.money(value)
end)
Window.read = notice.read
--@ The panel the server opened last, nil when it closed it
local current = nil
Window.closed = function()
    TriggerServerEvent("raven_skin:close", current)
end

--@ Panels without a place on the map, see server/desk.lua
local SCREENS <const> = {
    [-1] = { name = "wardrobe", icon = "hanger", wears = true, parts = {}, prices = {}, pay = book.features.shops and { cash = book.features.shops.cash, bank = book.features.shops.bank } or { cash = true, bank = true } },
    [-2] = { name = "staff", icon = "lock", staff = true, parts = {}, prices = {}, pay = {} },
    [-3] = book.creation,
}
local READY_MS <const> = 30000

--@ The player as far as the client knows, only to show the right shops
local person = { grade = 0, duty = true, gangs = Config.FrameworkGangs, item = Config.FrameworkItemCount }
function person.rank(name)
    return Config.FrameworkRank(name) or math.huge
end

local blocked = {}
--@ The shop the player asked for. The answer of the server belongs to it
local asked = nil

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

RegisterNetEvent("raven_skin:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

---@return boolean
local function free(shop)
    if next(blocked) then
        return false
    end
    if IsPedInAnyVehicle(PlayerPedId(), false) then
        tell("in_vehicle", "error")
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen", shop.name)
    if not allowed then
        tell(why or "refused", "error")
    end
    return allowed
end

---@param shop table|nil of the book
---@return boolean asked
local function ask(shop)
    if not shop or Window.at() or Offer.open() or not free(shop) then
        return false
    end
    asked = shop
    TriggerServerEvent("raven_skin:open", shop.index)
    return true
end

local function sees(shop)
    return Who.passes(shop.who, person)
end

local function readJob(job)
    job = Config.FrameworkJob(job)
    person.job, person.grade, person.duty = job and job.name, job and job.grade or 0, job ~= nil and job.onDuty ~= false
end

local function blipOf(shop)
    local look = shop.blip
    if type(look) ~= "table" then
        return nil
    end
    return { enable = look.enable ~= false, sprite = look.sprite, color = look.color, scale = look.scale, name = look.name or shop.label or L.ui[shop.name] or L.ui.shop }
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
    for _, shop in ipairs(book.shops) do
        local label = shop.label or L.ui[shop.name] or (shop.wears and L.ui.wardrobe or L.ui.shop)
        for i, at in ipairs(shop.points) do
            RavenPoints.add({
                key = shop.name, index = i, coords = vector3(at.x, at.y, at.z), radius = shop.radius, marker = shop.marker, blip = blipOf(shop), title = shop.title,
                object = turned(shop.object, at.w), ped = turned(shop.ped, at.w), vehicle = false, text = shop.text or L.press:format(shop.key, label),
                canSee = function()
                    return sees(shop)
                end,
                onExit = function()
                    if asked == shop then
                        asked = nil
                    end
                end,
            })
        end
    end
    RavenPoints.refreshBlips()
end

--@ One key for each letter the shops use, so the player can change them in the game settings
local keys = {}
for _, shop in ipairs(book.shops) do
    if not keys[shop.key] then
        keys[shop.key] = true
        local first <const> = shop.key == tostring(Config.Interact.key):upper()
        RavenPoints.input(first and Config.Interact.command or ("%s_%s"):format(Config.Interact.command, shop.key:lower()), L.open_key, shop.key, function(active)
            local found = book.byName[active.key]
            if found and found.key == shop.key then
                ask(found)
            end
        end)
    end
end

Offer.start(book)

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    readJob(data and data.job)
    build()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(job)
    readJob(job)
    RavenPoints.refreshBlips()
end)

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    Offer.gone()
    Window.close()
end)

AddEventHandler(Config.EventRoute.gang, function()
    RavenPoints.refreshBlips()
end)

--@ The character is not open for changes any more, whoever closed it, so nothing of the panel would work
AddEventHandler(Config.EventRoute.skinSession, function(editing)
    if not editing then
        Window.close()
    end
end)

--@ A new character has to be in the world before a camera can look at it
local function arrive()
    local stop = GetGameTimer() + READY_MS
    while (not NetworkIsPlayerActive(PlayerId()) or not IsScreenFadedIn() or GetIsLoadingScreenActive()) and GetGameTimer() < stop do
        Wait(100)
    end
end

RegisterNetEvent("raven_skin:window", function(index, number, skin, money, locks, closet, staff, again)
    local shop, wanted = book.shops[index] or SCREENS[index], asked
    asked, current = nil, number
    local creating = shop ~= nil and shop == book.creation
    --@ A script can have closed it for the player before the server answered, or they walked on
    if not shop or not creating and not free(shop) then
        return Window.closed()
    end
    if wanted == shop then
        local active = RavenPoints.active()
        if not active or active.key ~= shop.name then
            return Window.closed()
        end
    end
    if creating then
        arrive()
        RavenHooks.run("Creating", again == true)
        if current ~= number or not Config.FrameworkEditing() then
            return
        end
    end
    Window.show(shop, { skin, money, locks, closet, staff, again })
end)

RegisterNetEvent("raven_skin:denied", function()
    asked = nil
end)

for name, run in pairs({ answer = Window.answer, skin = Window.owned, closet = Window.closet, locks = Window.locks, lock = Window.lock, marks = Window.marks, undo = Window.undo, money = Window.balances }) do
    RegisterNetEvent("raven_skin:" .. name, run)
end

RegisterNetEvent("raven_skin:shut", function()
    current = nil
    Window.close(true)
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        readJob()
        build()
    end
end)

--@ Opens a shop of config.shops.lua. The player has to stand there, the server looks. From anywhere it is the export of the server
---@param shop string
---@return boolean asked The server has to say yes as well
exports("open", function(shop)
    return ask(book.byName[shop])
end)

--@ The creator of a new character stays open
---@return boolean closed
exports("close", function()
    local shop = Window.at()
    return shop ~= nil and shop ~= book.creation and Window.close()
end)

---@return string|false shop
exports("isOpen", function()
    local shop = Window.at()
    return shop and shop.name or false
end)

--@ The shops the player can use now
---@return table[] shops { { name, label, parts, points }, ... }
exports("getShops", function()
    local out = {}
    for _, shop in ipairs(book.shops) do
        if sees(shop) then
            out[#out + 1] = { name = shop.name, label = shop.label or L.ui[shop.name], parts = shop.parts, points = shop.points }
        end
    end
    return out
end)

--@ true keeps the panels closed while the player is handcuffed or in a game of yours. They open again when every script that closed
--@ them gave them back or stopped. The creator of a new character is not closed by it
exports("block", function(value)
    blocked[GetInvokingResource() or GetCurrentResourceName()] = value == true or nil
    if next(blocked) and Window.at() ~= book.creation then
        Window.close()
    end
end)

AddEventHandler("onResourceStop", function(name)
    blocked[name] = nil
end)
