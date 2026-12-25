PhoneSettings = {}

--@ What a character set on the phone. The page sends all of it, and only what is known and allowed is kept

local Settings = PhoneSettings

--@ Bytes of the saved text
Settings.MOST = 4000
local PAGES <const> = 6
local PER_PAGE <const> = 20
local DOCK <const> = 4

local function names(list)
    local out = {}
    for i = 1, #(list or {}) do
        out[type(list[i]) == "table" and list[i].name or list[i]] = true
    end
    return out
end

local function whole(value, low, high)
    value = tonumber(value)
    if not value or value ~= value or value < low or value > high then
        return nil
    end
    return math.floor(value)
end

---@param value string "wine", or "p:" and the name of a picture
local function wall(value, known)
    if type(value) ~= "string" then
        return nil
    end
    if known[value] or value:match("^p:[%l%d]+$") and #value == 14 then
        return value
    end
end

--@ The id of an app. The ones of other resources may come later than this, so only the form is checked
function Settings.appId(value)
    return type(value) == "string" and #value <= 32 and value:match("^[%l%d][%l%d_%-]*$") ~= nil
end

local function ids(list, most, seen)
    local out = {}
    if type(list) ~= "table" then
        return out
    end
    for i = 1, most do
        local id = list[i]
        if id == nil then
            break
        end
        if Settings.appId(id) and not seen[id] then
            seen[id] = true
            out[#out + 1] = id
        end
    end
    return out
end

--@ A new phone
---@param config table Config
---@return table settings
function Settings.fresh(config)
    local d = config.Defaults
    local out = {
        theme = d.theme, clock = d.clock, hour24 = d.hour24 ~= false, text = d.text, lock = d.lock, home = d.home,
        ring = d.ring, call = d.call, ping = d.ping, finish = config.Finishes[1].name, silent = d.silent == true,
        vibrate = d.vibrate or "silent", around = d.around ~= false, still = d.still == true,
        --@ The bank app does not show how much there is
        cover = d.cover == true,
        --@ People nearby can send a contact or the number of an account
        near = d.near ~= false,
        --@ until ends it by itself, days is a bit for each weekday with Sunday first, calls says who still rings: 0 nobody, 1 favourites,
        --@ 2 contacts, 3 everybody. again lets a second call within a few minutes through, apps are the ones that may still notify
        quiet = { on = false, ["until"] = 0, from = 0, to = 0, days = 127, calls = d.quietCalls or 1, again = d.quietAgain ~= false, apps = {} },
        --@ hide: calls go out without the number
        peek = d.peek ~= false, widgets = d.widgets ~= false, hide = d.hide == true, pages = { {} }, dock = {}, mute = {},
        --@ Apps the player got from the store, apps of a new phone they removed, and apps they took off the home screen
        apps = {}, gone = {}, away = {},
    }
    local docked = {}
    for _, id in ipairs(config.Dock or {}) do
        docked[id] = true
    end
    for _, app in ipairs(config.Apps) do
        if app.enable ~= false and (app.keep or app.preinstalled) then
            if docked[app.id] and #out.dock < DOCK then
                out.dock[#out.dock + 1] = app.id
            else
                out.pages[1][#out.pages[1] + 1] = app.id
            end
        end
    end
    return out
end

--@ raw is what the page or the database says. A value that is wrong is the one of a new phone
---@return table settings
function Settings.clean(raw, config)
    local out = Settings.fresh(config)
    if type(raw) ~= "table" then
        return out
    end
    if raw.theme == "dark" or raw.theme == "light" or raw.theme == "auto" then
        out.theme = raw.theme
    end
    if raw.clock == "real" or raw.clock == "game" then
        out.clock = raw.clock
    end
    for _, key in ipairs({ "hour24", "silent", "peek", "widgets", "hide", "around", "still", "cover", "near" }) do
        if type(raw[key]) == "boolean" then
            out[key] = raw[key]
        end
    end
    if raw.vibrate == "always" or raw.vibrate == "silent" or raw.vibrate == "never" then
        out.vibrate = raw.vibrate
    end
    out.text = whole(raw.text, 0, 3) or out.text
    local walls = names(config.Wallpapers)
    out.lock = wall(raw.lock, walls) or out.lock
    out.home = wall(raw.home, walls) or out.home
    if type(raw.ring) == "string" and names(config.Tones.rings)[raw.ring] then
        out.ring = raw.ring
    end
    if type(raw.call) == "string" and names(config.Tones.rings)[raw.call] then
        out.call = raw.call
    end
    if type(raw.ping) == "string" and names(config.Tones.pings)[raw.ping] then
        out.ping = raw.ping
    end
    if type(raw.finish) == "string" and names(config.Finishes)[raw.finish] then
        out.finish = raw.finish
    end
    if type(raw.quiet) == "table" then
        local q = raw.quiet
        out.quiet = {
            on = q.on == true, ["until"] = whole(q["until"], 0, 1 << 42) or 0, from = whole(q.from, 0, 1439) or 0, to = whole(q.to, 0, 1439) or 0,
            days = whole(q.days, 0, 127) or 127, calls = whole(q.calls, 0, 3) or 1, again = q.again ~= false, apps = ids(q.apps, 60, {}),
        }
    end
    for _, key in ipairs({ "apps", "gone", "away" }) do
        out[key] = ids(raw[key], 60, {})
    end
    if type(raw.pages) == "table" and type(raw.dock) == "table" then
        local seen = {}
        out.dock = ids(raw.dock, DOCK, seen)
        out.pages = {}
        for i = 1, PAGES do
            if type(raw.pages[i]) ~= "table" then
                break
            end
            local page = ids(raw.pages[i], PER_PAGE, seen)
            if #page > 0 or i == 1 then
                out.pages[#out.pages + 1] = page
            end
        end
        if #out.pages == 0 then
            out.pages[1] = {}
        end
    end
    if type(raw.mute) == "table" then
        out.mute = {}
        local count = 0
        for id, how in pairs(raw.mute) do
            --@ 1 shows nothing at all, 2 makes no sound, 4 hides the text on the lock screen, 8 shows no banner. They add up
            if Settings.appId(id) and whole(how, 1, 15) and count < 60 then
                count = count + 1
                out.mute[id] = whole(how, 1, 15)
            end
        end
    end
    return out
end

return Settings
