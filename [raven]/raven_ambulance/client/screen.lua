MedicScreen = {}

--@ The page. It never takes the focus: keys come through client/keys.lua, and every number in it counts by itself

local Screen = MedicScreen

local book <const> = MedicBook.new(Config)
local on <const> = book.features.screen ~= false
local ready, waiting = false, {}

local function post(message)
    if ready then
        SendNUIMessage(message)
    else
        waiting[#waiting + 1] = message
    end
end

RegisterNUICallback("ready", function(_, done)
    done({
        locale = Config.Locale.ui, currency = Config.Currency, scale = tonumber((Config.Screen or {}).scale) or 1, line = tonumber((Config.Screen or {}).line) or 1500,
        giveup = book.settings.giveup.fee,
    })
    ready = true
    for _, message in ipairs(waiting) do
        SendNUIMessage(message)
    end
    waiting = {}
end)

---@param view table { style, left, since, buttons = { { key, name, ... } }, ... } see client/down.lua
function Screen.show(view)
    if on then
        post({ action = "show", view = view })
    end
end

function Screen.hide()
    if on then
        waiting = {}
        post({ action = "hide" })
    end
end

--@ Something small changed: near, team, hold, watch or hidden
function Screen.tell(action, value)
    if on then
        post({ action = action, value = value })
    end
end

---@return boolean
function Screen.on()
    return on
end

return Screen
