local Core, A = AdminCore, AdminActions
local Math = AdminRestartMath
local fail = Core.fail
local cfg = Config.Restarts or {}
local times = Math.parse(cfg.Times)
local marks = cfg.Warn or { 30, 15, 10, 5, 1 }
local clock = cfg.Countdown == nil and 5 or tonumber(cfg.Countdown) or 0

local plan
local running = false

--@ false = from the server itself, the client writes Config.Restarts.By
local function announce(key, ...)
    TriggerClientEvent("raven_admin:announce", -1, false, Config.FrameworkMessage(key, "info", ...))
end

local function stopClock(old)
    if old and old.counting then
        RavenHooks.run("RestartCountdown", false)
    end
end

local function schedule()
    local secs = Math.untilNext(times, os.date("*t"))
    if secs then
        plan = { at = os.time() + secs, kind = "auto", done = {} }
    else
        plan = nil
    end
end

local function public()
    if not plan then
        return nil
    end
    return { at = plan.at, kind = plan.kind, by = plan.by, now = os.time() }
end

local function saveOnce()
    local p = promise.new()
    local ok = pcall(Config.FrameworkSaveAll, function(success)
        p:resolve(success == true)
    end)
    if not ok then
        return nil
    end
    SetTimeout(30000, function()
        p:resolve(false)
    end)
    return Citizen.Await(p)
end

local function loaded()
    local ok, list = pcall(Config.FrameworkOnline)
    return ok and type(list) == "table" and #list or 0
end

local function shutdown()
    running = true
    announce("RestartNow")
    Console.staff("restart", "the server restarts now, the players are saved first")
    local deadline = GetGameTimer() + 90000
    while GetGameTimer() < deadline do
        local saved = saveOnce()
        if saved ~= false then
            break
        end
        Wait(2000)
    end
    for _, id in ipairs(GetPlayers()) do
        DropPlayer(id, Locale.RestartKick)
    end
    deadline = GetGameTimer() + 60000
    while GetGameTimer() < deadline and loaded() > 0 do
        Wait(500)
    end
    local finished = false
    CreateThread(function()
        RavenHooks.ask("OnRestart")
        finished = true
    end)
    deadline = GetGameTimer() + 30000
    while GetGameTimer() < deadline and not finished do
        Wait(100)
    end
    Wait(1000)
    ExecuteCommand("quit \"raven_admin restart\"")
end

CreateThread(function()
    schedule()
    while true do
        Wait(1000)
        if plan and not running then
            local left = plan.at - os.time()
            if left <= 0 then
                shutdown()
                return
            end
            local mark = Math.warn(left, marks, plan.done)
            if mark then
                local minutes = math.max(1, math.ceil(left / 60))
                announce("RestartWarn", minutes)
            end
            if not plan.counting and left <= clock * 60 then
                plan.counting = true
                RavenHooks.run("RestartCountdown", left)
            end
        end
    end
end)

A.restart = { perm = "restart", run = function(ctx, p)
    if p.op == "status" then
        return { ok = true, plan = public(), times = cfg.Times or {} }
    end
    if running then
        return fail("restarting")
    end
    if p.op == "plan" then
        local minutes = math.tointeger(tonumber(p.minutes))
        if not minutes or minutes < 1 or minutes > 240 then
            return fail("bad")
        end
        stopClock(plan)
        plan = { at = os.time() + minutes * 60, kind = "manual", by = ctx.name, done = {} }
        Core.log(ctx, "restart_plan", "Restart planned", ("in %d minutes"):format(minutes))
        return { ok = true, plan = public() }
    end
    if p.op == "cancel" then
        if not plan then
            return fail("bad")
        end
        local was = plan
        plan = nil
        stopClock(was)
        if was.kind == "auto" then
            local secs = Math.untilNext(times, os.date("*t", was.at + 60))
            if secs then
                plan = { at = was.at + 60 + secs, kind = "auto", done = {} }
            end
        else
            schedule()
        end
        local warned = false
        for _ in pairs(was.done) do
            warned = true
            break
        end
        if warned then
            announce("RestartCancelled")
        end
        Core.log(ctx, "restart_cancel", "Restart cancelled", os.date("%H:%M", was.at))
        return { ok = true, plan = public() }
    end
    return fail("bad")
end }
