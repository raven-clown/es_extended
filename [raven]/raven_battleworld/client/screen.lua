BattleScreen = {}

--@ The page. It gets everything it can not know by itself once, when it is ready, and only changes afterwards. Its clocks run by themselves

local Screen, Wire, Boards = BattleScreen, BattleWire, BattleBoards

local function quiet()
end

Screen.features = BattleFeatures.read(Config.Features, quiet)
Screen.settings = BattleSettings.read(Config, Screen.features, joaat, quiet)

local features <const>, settings <const> = Screen.features, Screen.settings
local LOOK <const> = "raven_battleworld_look"
local ready, waiting = false, {}

---@param action string
---@param value any
function Screen.send(action, value)
    local message = { action = action, value = value }
    if ready then
        SendNUIMessage(message)
    else
        waiting[#waiting + 1] = message
    end
end

--@ "theme" or "slant", what the player picked when the config lets them
---@return string
function Screen.look()
    local own = Config.LookChoice ~= false and GetResourceKvpString(LOOK) or nil
    return own == "slant" and "slant" or own == "theme" and "theme" or BattleSettings.LOOKS[settings.look]
end

---@return boolean ok
function Screen.setLook(name)
    if Config.LookChoice == false or name ~= "theme" and name ~= "slant" then
        return false
    end
    SetResourceKvp(LOOK, name)
    Screen.send("look", name)
    return true
end

local function weapons()
    local out = {}
    for i, weapon in ipairs(settings.weapons.list) do
        out[i] = { name = weapon.name, label = Config.FrameworkWeaponLabel(weapon.name), kind = weapon.kind, most = weapon.most or -1, main = weapon.main, hidden = weapon.hidden or nil }
    end
    return out
end

local function arenas()
    local out = {}
    for i, arena in ipairs(settings.arenas) do
        local bases = {}
        for side, base in ipairs(arena.bases) do
            bases[side] = { x = base.x, y = base.y }
        end
        out[i] = { name = Config.Locale.arenas[arena.name] or arena.name, x = arena.x, y = arena.y, radius = arena.radius, base = arena.base, bases = bases }
    end
    return out
end

local function buffs()
    local out = {}
    for i, buff in ipairs(settings.buffs) do
        out[i] = { name = Config.Locale.buffs[buff.name] or buff.name, icon = buff.icon }
    end
    return out
end

local function kits()
    local out = {}
    for i, kit in ipairs(settings.kits) do
        out[i] = { name = Config.Locale.kits[kit.name] or kit.name, weapons = kit.list, armour = kit.armour }
    end
    return out
end

local function awards()
    local out = {}
    for i, award in ipairs(settings.awards) do
        out[i] = award.name
    end
    return out
end

--@ Tables of the config that can be missing
local function part(raw, usual)
    local out = {}
    raw = type(raw) == "table" and raw or {}
    for key, value in pairs(usual) do
        out[key] = type(raw[key]) == type(value) and raw[key] or value
    end
    return out
end

local function room()
    local out = {}
    for key, value in pairs(settings.room) do
        out[key] = value
    end
    out.spectate = settings.spectate.usual
    return out
end

function Screen.config()
    return {
        locale = Config.Locale.ui, scale = tonumber(Config.Scale) or 1, look = Screen.look(), choice = Config.LookChoice ~= false, features = features,
        weapons = weapons(), arenas = arenas(), buffs = buffs(), kits = kits(), awards = awards(), pictures = Config.Bag.pictures(), extension = Config.Bag.extension, fists = Config.FrameworkWeaponLabel("WEAPON_UNARMED"),
        room = room(), breaks = settings.breaks, points = { on = settings.points.on and features.points ~= false, change = settings.points.change, most = settings.points.most, modes = settings.points.modes },
        lock = settings.lock, story = features.story ~= false and settings.story ~= false, finale = { winner = settings.finale.winner, victory = settings.finale.victory, most = part(Config.Victory, { most = 5 }).most }, resume = settings.round.resume, intro = settings.round.intro,
        result = settings.round.result, revive = settings.revive.seconds, colors = part(Config.Colors, { "#0aaffb", "#f0924a" }),
        bar = part(Config.Bar, { top = 16, scale = 1.0, hurry = 10 }), feed = part(Config.Feed, { side = "right", top = 112, edge = 30, scale = 1.0, rows = 4, seconds = 6 }),
        schedule = { days = settings.schedule.days, note = settings.schedule.note }, challenge = { rank = settings.challenge.rank, story = settings.challenge.story },
        reports = settings.reports, correct = settings.correct, logs = Wire.LOG, to = Wire.TO,
        buffBar = part(Config.BuffBar, { bottom = 44, scale = 1.0 }), actions = Wire.DO, keys = BattleKeys.labels(),
        memory = { period = Boards.PERIODS[settings.memory.ranking.period], sort = Boards.SORTS[settings.memory.ranking.sort] },
    }
end

RegisterNUICallback("ready", function(_, done)
    done(Screen.config())
    ready = true
    for _, message in ipairs(waiting) do
        SendNUIMessage(message)
    end
    waiting = {}
end)

return Screen
