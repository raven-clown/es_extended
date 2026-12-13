local Core, A = AdminCore, AdminActions
local Clock, Input = AdminClock, AdminInput
local fail = Core.fail
local W = Config.World

AdminWorld = {}
local World = AdminWorld

local types = {}
for _, name in ipairs(W.Types) do
    types[name] = true
end

local state

local function publish()
    GlobalState.raven_world = {
        weather = state.weather,
        minutes = state.clock.minutes,
        at = state.clock.at,
        rate = state.clock.rate,
        freeze = state.clock.freeze,
        blackout = state.blackout,
        blend = W.Blend,
    }
    SetResourceKvp("world", json.encode({ weather = state.weather, blackout = state.blackout, freeze = state.clock.freeze, minutes = Clock.rebase(state.clock, os.time()).minutes }))
end

local function load()
    local saved
    local raw = GetResourceKvpString("world")
    if raw then
        local ok, v = pcall(json.decode, raw)
        saved = ok and type(v) == "table" and v or nil
    end
    local minutes = (W.Hour or 12) * 60 + (W.Minute or 0)
    state = {
        weather = saved and types[saved.weather] and saved.weather or W.Weather,
        blackout = saved and saved.blackout == true or false,
        clock = {
            minutes = saved and tonumber(saved.minutes) or minutes,
            at = os.time(),
            rate = math.max(100, tonumber(W.MinuteMs) or 2000),
            freeze = (saved and saved.freeze == true) or (not saved and W.FreezeTime == true),
        },
    }
end

function World.public()
    if not W.Enabled or not state then
        return nil
    end
    local h, m = Clock.at(state.clock, os.time())
    return { weather = state.weather, hour = h, minute = m, freeze = state.clock.freeze, blackout = state.blackout, types = W.Types }
end

function World.setWeather(name)
    if not state or type(name) ~= "string" or not types[name:upper()] then
        return false
    end
    state.weather = name:upper()
    publish()
    return true
end

function World.setTime(hour, minute)
    local clock = state and Clock.set(state.clock, os.time(), hour, minute)
    if not clock then
        return false
    end
    state.clock = clock
    publish()
    return true
end

A.world = { perm = "world", run = function(ctx, p)
    if not W.Enabled or not state then
        return fail("world_off")
    end
    local changes = {}
    if p.hour ~= nil and not Clock.set(state.clock, os.time(), p.hour, p.minute or 0) then
        return fail("bad")
    end
    if p.weather ~= nil then
        if not World.setWeather(p.weather) then
            return fail("bad")
        end
        changes[#changes + 1] = "weather " .. state.weather
    end
    if p.hour ~= nil then
        if not World.setTime(p.hour, p.minute or 0) then
            return fail("bad")
        end
        changes[#changes + 1] = ("time %02d:%02d"):format(p.hour, p.minute or 0)
    end
    if type(p.freeze) == "boolean" then
        state.clock = Clock.rebase(state.clock, os.time())
        state.clock.freeze = p.freeze
        changes[#changes + 1] = p.freeze and "time frozen" or "time running"
    end
    if type(p.blackout) == "boolean" then
        state.blackout = p.blackout
        changes[#changes + 1] = p.blackout and "blackout on" or "blackout off"
    end
    if #changes == 0 then
        return fail("bad")
    end
    publish()
    Core.log(ctx, "world", "World", table.concat(changes, ", "))
    return { ok = true, world = World.public() }
end }

local lastAnnounce = {}

A.announce = { perm = "announce", run = function(ctx, p)
    local text = Input.text(p.text, 3, 300)
    if not text then
        return fail("reason")
    end
    local now = GetGameTimer()
    if lastAnnounce[ctx.src] and now - lastAnnounce[ctx.src] < 5000 then
        return fail("slow")
    end
    lastAnnounce[ctx.src] = now
    TriggerClientEvent("raven_admin:announce", -1, { text = text, by = ctx.name, seconds = Config.AnnounceSeconds })
    Core.log(ctx, "announce", "Announcement", text)
    return { ok = true }
end }

local function everyone(kind, fn)
    return { perm = "everyone", run = function(ctx, p)
        if p.confirm ~= true then
            return fail("bad")
        end
        local n = Core.each(function(xPlayer)
            fn(xPlayer.source)
        end)
        Core.log(ctx, kind .. "_all", kind == "heal" and "Heal everyone" or "Revive everyone", ("%d players"):format(n))
        return { ok = true, given = n }
    end }
end

A.healAll = everyone("heal", function(src) Core.heal(src) end)
A.reviveAll = everyone("revive", function(src) Core.revive(src) end)

if W.Enabled then
    load()
    publish()
    exports("setWeather", World.setWeather)
    exports("setTime", World.setTime)
    exports("getWorld", World.public)
end
