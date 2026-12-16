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

local function owner()
    return GetResourceState("raven_weather") == "started"
end

local function publish()
    if owner() then
        return
    end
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

local function external()
    local ok, w = pcall(function()
        return exports.raven_weather:getState()
    end)
    if not ok or type(w) ~= "table" then
        return nil
    end
    return { weather = w.weather, hour = w.hour, minute = w.minute, freeze = w.freeze, blackout = w.blackout, types = w.types or W.Types }
end

local remote = {
    setWeather = function(name) return exports.raven_weather:setWeather(name) end,
    setTime = function(hour, minute) return exports.raven_weather:setTime(hour, minute) end,
    setFreeze = function(value) return exports.raven_weather:setFreeze(value) end,
    setBlackout = function(value) return exports.raven_weather:setBlackout(value) end,
}

local function call(name, a, b)
    local ok, result = pcall(remote[name], a, b)
    return ok and result == true
end

function World.public()
    if not W.Enabled then
        return nil
    end
    if owner() then
        return external()
    end
    if not state then
        return nil
    end
    local h, m = Clock.at(state.clock, os.time())
    return { weather = state.weather, hour = h, minute = m, freeze = state.clock.freeze, blackout = state.blackout, types = W.Types }
end

function World.setWeather(name)
    if owner() then
        return call("setWeather", name)
    end
    if not state or type(name) ~= "string" or not types[name:upper()] then
        return false
    end
    state.weather = name:upper()
    publish()
    return true
end

function World.setTime(hour, minute)
    if owner() then
        return call("setTime", hour, minute)
    end
    local clock = state and Clock.set(state.clock, os.time(), hour, minute)
    if not clock then
        return false
    end
    state.clock = clock
    publish()
    return true
end

local function viaWeather(ctx, p)
    local changes = {}
    if p.hour ~= nil and not Clock.set({ minutes = 0, at = 0, rate = 2000 }, 0, p.hour, p.minute or 0) then
        return fail("bad")
    end
    if p.weather ~= nil then
        if type(p.weather) ~= "string" or not call("setWeather", p.weather) then
            return fail("bad")
        end
        changes[#changes + 1] = "weather " .. p.weather:upper()
    end
    if p.hour ~= nil then
        if not call("setTime", p.hour, p.minute or 0) then
            return fail("bad")
        end
        changes[#changes + 1] = ("time %02d:%02d"):format(p.hour, p.minute or 0)
    end
    if type(p.freeze) == "boolean" and call("setFreeze", p.freeze) then
        changes[#changes + 1] = p.freeze and "time frozen" or "time running"
    end
    if type(p.blackout) == "boolean" and call("setBlackout", p.blackout) then
        changes[#changes + 1] = p.blackout and "blackout on" or "blackout off"
    end
    if #changes == 0 then
        return fail("bad")
    end
    Core.log(ctx, "world", "World", table.concat(changes, ", "))
    return { ok = true, world = World.public() }
end

A.world = { perm = "world", run = function(ctx, p)
    if W.Enabled and owner() then
        return viaWeather(ctx, p)
    end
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
    if owner() then
        GlobalState.raven_world = nil
    end
    publish()
    AddEventHandler("onResourceStart", function(name)
        if name == "raven_weather" then
            GlobalState.raven_world = nil
        end
    end)
    AddEventHandler("onResourceStop", function(name)
        if name == "raven_weather" then
            publish()
        end
    end)
    exports("setWeather", World.setWeather)
    exports("setTime", World.setTime)
    exports("getWorld", World.public)
end
