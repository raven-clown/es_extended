AgencyScreen = {}

--@ The page. What is sent before it is there waits for it

local Screen = AgencyScreen

local book <const> = AgencyBook.new(Config)
local ready, waiting = false, {}

---@param action string
function Screen.send(action, value)
    local message = { action = action, value = value }
    if ready then
        SendNUIMessage(message)
    else
        waiting[#waiting + 1] = message
    end
end

--@ What the page has to know once
local function config()
    local features, settings = book.features, book.settings
    return {
        locale = Config.Locale.ui, currency = Config.Currency or "$", bank = features.bank ~= false, history = features.history ~= false, shifts = features.shifts ~= false,
        phone = features.phone ~= false, button = features.duty and features.duty.button or false, points = features.duty and features.duty.points or false,
        invite = features.invite, rank = features.rank ~= false, kick = features.kick ~= false, quit = features.quit ~= false,
        pay = features.pay, least = settings.kick.least, most = settings.kick.most, side = settings.invite.side, top = settings.invite.top,
    }
end

RegisterNUICallback("ready", function(_, done)
    done(config())
    ready = true
    for _, message in ipairs(waiting) do
        SendNUIMessage(message)
    end
    waiting = {}
end)

return Screen
