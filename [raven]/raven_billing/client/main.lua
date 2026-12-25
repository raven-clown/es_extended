local Window, Wire, Things = BillWindow, BillWire, RavenThings
local L <const> = Config.Locale
local book <const> = BillBook.new(Config)

local notice <const> = RavenNotice.new(L, function(value)
    return Window.money(value)
end)

local job = nil
local blocked = {}
--@ The place the player asked from: { name, index }. The answer of the server belongs to it
local asked = nil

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

RegisterNetEvent("raven_billing:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

---@return boolean
local function free(name)
    if next(blocked) then
        return false
    end
    local allowed, why = RavenHooks.allow("CanOpen", name)
    if not allowed then
        tell(why or "refused", "error")
    end
    return allowed
end

---@param name string "bills", "pad" or "office"
---@param point table|nil of the book
---@return boolean asked
local function ask(name, point)
    if Window.shown() or not Wire.WINDOWS[name] or not free(name) then
        return false
    end
    asked = point and point.name or nil
    TriggerServerEvent("raven_billing:open", Wire.WINDOWS[name], point and point.index or nil)
    return true
end

local function blipOf(place)
    local look = place.blip
    if type(look) ~= "table" then
        return nil
    end
    return { enable = look.enable ~= false, sprite = look.sprite, color = look.color, scale = look.scale, name = look.name or place.label }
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
    for _, place in ipairs(book.points) do
        for i, coords in ipairs(place.points) do
            RavenPoints.add({
                key = place.name, index = i, coords = vector3(coords.x, coords.y, coords.z), radius = place.radius, marker = place.marker, blip = blipOf(place), title = place.title,
                object = turned(place.object, coords.w), ped = turned(place.ped, coords.w), vehicle = false, text = place.text or L["press_" .. place.window],
                canSee = function()
                    return Things.jobOk(place.jobs, job and job.name, job and job.grade)
                end,
                onExit = function()
                    if Window.place() == place.name then
                        Window.close()
                    end
                end,
            })
        end
    end
    RavenPoints.refreshBlips()
end

if #book.points > 0 then
    RavenPoints.input(Config.Interact.command, L.open_key, Config.Interact.key, function(active)
        for _, place in ipairs(book.points) do
            if place.name == active.key then
                return ask(place.window, place)
            end
        end
        return false
    end)
end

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

RegisterNetEvent("raven_billing:window", function(index, data)
    local name, place = Wire.WINDOW[index], asked
    asked = nil
    --@ A script can have closed it for the player before the server answered
    if not name or not free(name) then
        return TriggerServerEvent("raven_billing:close")
    end
    Window[name](place, data)
end)

RegisterNetEvent("raven_billing:admin", function(writers)
    if not free("admin") then
        return TriggerServerEvent("raven_billing:close")
    end
    asked = nil
    Window.admin(writers)
end)

RegisterNetEvent("raven_billing:bills", function(rows, cash, bank, plan)
    Window.update(rows, cash, bank, plan)
end)

RegisterNetEvent("raven_billing:disputes", function(rows)
    Window.disputes(rows)
end)

RegisterNetEvent("raven_billing:answer", function(request, ok, ...)
    Window.answer(request, ok, ...)
end)

RegisterNetEvent("raven_billing:slip", function(...)
    Window.slip(...)
end)

RegisterNetEvent("raven_billing:shut", function()
    Window.close()
end)

Window.book = book
Window.read = notice.read
Window.closed = function()
    TriggerServerEvent("raven_billing:close")
end

for name, how in pairs(type(Config.Open) == "table" and Config.Open or {}) do
    if Wire.WINDOWS[name] and type(how) == "table" and type(how.command) == "string" and how.command ~= "" then
        RegisterCommand(how.command, function()
            ask(name)
        end, false)
        RegisterKeyMapping(how.command, L["key_" .. name], "keyboard", how.key or "")
        TriggerEvent("chat:addSuggestion", "/" .. how.command, L["key_" .. name])
    end
end

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        job = Config.FrameworkJob()
        build()
    end
end)

---@param name string|nil "bills" when left out, "pad" or "office"
---@return boolean asked The server has to say yes as well
exports("open", function(name)
    return ask(name or "bills")
end)

---@return boolean closed
exports("close", function()
    return Window.close()
end)

---@return string|false name
exports("isOpen", function()
    return Window.shown() or false
end)

--@ true keeps the windows closed while the player is handcuffed or in a game of yours. They open again when every script that closed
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
