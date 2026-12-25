MedicScreen = {}

--@ The page. While a player is down it never takes the focus: keys come through client/keys.lua, and every number in it counts by itself

local Screen = MedicScreen

local book <const> = MedicBook.new(Config)
local on <const> = book.features.screen ~= false
local ready, waiting = false, {}

--@ ofBody is true for what belongs to being down
local function post(message, ofBody)
    if ready then
        SendNUIMessage(message)
    else
        waiting[#waiting + 1] = { message = message, ofBody = ofBody }
    end
end

RegisterNUICallback("ready", function(_, done)
    done({
        locale = Config.Locale.ui, currency = Config.Currency, scale = tonumber((Config.Screen or {}).scale) or 1, line = tonumber((Config.Screen or {}).line) or 1500,
        giveup = book.settings.giveup.fee, window = MedicWindow.config(), keys = { take = MedicKeys.label("take"), pass = MedicKeys.label("pass"), more = MedicKeys.label("more") },
    })
    ready = true
    for _, entry in ipairs(waiting) do
        SendNUIMessage(entry.message)
    end
    waiting = {}
end)

---@param view table { style, left, since, buttons = { { key, name, ... } }, ... } see client/down.lua
function Screen.show(view)
    if on then
        post({ action = "show", view = view }, true)
    end
end

function Screen.hide()
    if not on then
        return
    end
    for i = #waiting, 1, -1 do
        if waiting[i].ofBody then
            table.remove(waiting, i)
        end
    end
    post({ action = "hide" }, true)
end

--@ Something small changed: near, team, hold, watch, line or hidden
function Screen.tell(action, value)
    if on then
        post({ action = action, value = value }, true)
    end
end

--@ For the window and the cards of the medics, they do not belong to Features.screen
function Screen.send(action, value)
    post({ action = action, value = value })
end

---@return boolean
function Screen.on()
    return on
end

return Screen
