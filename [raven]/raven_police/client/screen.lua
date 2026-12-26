PoliceScreen = {}

--@ The page. What is sent before it is there waits for it

local Screen, Me, Keys, Wire = PoliceScreen, PoliceMe, PoliceKeys, PoliceWire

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
    local features, settings = Me.book.features, Me.book.settings
    local kinds, results = {}, {}
    for i, kind in ipairs(settings.kinds) do
        kinds[i] = kind.label
    end
    for code = 1, Wire.CHOSEN do
        if settings.board.results[code] ~= nil then
            results[#results + 1] = code
        end
    end
    return {
        locale = Config.Locale.ui, scale = settings.scale, kinds = kinds, results = results, ends = Wire.ENDS, history = features.history ~= false, latest = settings.board.latest,
        cards = features.board and features.board.cards or false, officers = features.board and features.board.officers or false, picture = settings.board.picture or false,
        muted = PoliceAlerts.muted(), hold = Keys.label("hold"), most = settings.alerts.most, side = settings.alerts.side, top = settings.alerts.top, full = settings.board.officers,
        card = { place = settings.card.place, bottom = settings.card.bottom, photo = features.card and features.card.photo or false },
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
