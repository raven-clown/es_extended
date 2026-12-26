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

local PAUSE_MS <const> = 500
--@ What is on the screen for longer: { [what] = true }
local shown, looking = {}, false

--@ The cards with a time go away behind the map and the settings of the game. Only runs while there is one
---@param what string
---@param on boolean
function Screen.behind(what, on)
    shown[what] = on or nil
    if looking or not on then
        return
    end
    looking = true
    CreateThread(function()
        local paused = false
        while next(shown) do
            local pause = IsPauseMenuActive() and true or false
            if pause ~= paused then
                paused = pause
                Screen.send("behind", paused)
            end
            Wait(PAUSE_MS)
        end
        looking = false
        if paused then
            Screen.send("behind", false)
        end
    end)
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
    local groups, charges, prisons = {}, {}, {}
    for i, group in ipairs(settings.groups) do
        groups[i] = group.label
    end
    for i, charge in ipairs(settings.charges) do
        charges[i] = { label = charge.label, group = charge.group, fine = charge.fine, minutes = charge.minutes, off = charge.off }
    end
    for i, place in ipairs(settings.places) do
        prisons[i] = { label = place.label, most = place.most, enable = place.enable }
    end
    return {
        groups = groups, charges = charges, prisons = prisons, stars = PoliceWindow.stars(), charge = { distance = settings.charge.distance, most = settings.charge.most, fine = settings.charge.fine, change = settings.charge.change },
        jail = { least = settings.jail.least, most = settings.jail.most, reason = settings.jail.reason, run = settings.jail.offline == "run" },
        wanted = features.wanted and { days = settings.wanted.days, usual = settings.wanted.usual, reason = settings.wanted.reason, watch = features.wanted.watch } or false,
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
