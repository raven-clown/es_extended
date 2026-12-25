MenuPage = {}

local ready = false
local HEARD_MS <const> = 85
local heard = 0

function MenuPage.isReady()
    return ready
end

--@ Nothing is sent before the page listens, whoever opened a menu until then is shown by after()
function MenuPage.send(message)
    if ready then
        SendNUIMessage(message)
    end
end

--@ The key the player has for a command now, the one of the config is only the first one
local function keyOf(name, first)
    local bound = GetControlInstructionalButton(0, joaat("+raven_menu_" .. name) | 0x80000000, true)
    return type(bound) == "string" and bound:match("^t_(.+)$") or first or nil
end

function MenuPage.keys(settings)
    local out = {}
    for name, first in pairs(settings.keys) do
        out[name] = keyOf(name, first)
    end
    return out
end

---@param after fun() Runs once the page knows its texts
function MenuPage.onReady(settings, after)
    RegisterNUICallback("ready", function(_, cb)
        cb({})
        ready = true
        local on = settings.features
        SendNUIMessage({
            action = "setup",
            texts = Config.Locale,
            scale = settings.scale,
            motion = settings.motion,
            margin = settings.margin,
            letters = settings.letters,
            on = { colors = on.colors ~= false, counter = on.counter ~= false, hints = on.hints ~= false },
        })
        after()
    end)
end

---@param held? boolean Steps of a held key do not sound every time
function MenuPage.play(settings, name, held)
    if not settings.features.sounds or held and GetGameTimer() - heard < HEARD_MS then
        return
    end
    heard = GetGameTimer()
    local sound = type(Config.Sounds) == "table" and Config.Sounds[name]
    if not sound or RavenHooks.blocks("PlaySound", name) then
        return
    end
    if type(sound) == "string" then
        if GetResourceState("raven_notify") == "started" then
            exports.raven_notify:playSound(sound)
        end
    elseif type(sound) == "table" then
        PlaySoundFrontend(-1, sound.name, sound.set, true)
    end
end
