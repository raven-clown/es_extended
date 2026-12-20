local cfg = Config.Guard
if not cfg or not cfg.Enabled then
    return
end

local states = {}
local ALIVE_MS <const> = 5000
local SETTLE_MS <const> = 120000
local lastProvider = Media.provider()
local providerSince = GetGameTimer()

---Misses from before a capture resource came up say nothing about the player.
local function unsettle()
    providerSince = GetGameTimer()
    for _, s in pairs(states) do
        s.probeMisses, s.missSent = 0, nil
    end
end

AddEventHandler("onResourceStart", function(name)
    if Media.uses(name) then
        unsettle()
    end
end)

local function flag(src, reason, detail)
    if GetResourceState("raven_core") == "started" then
        local ok = pcall(function()
            exports.raven_core:flag(src, reason, detail)
        end)
        if ok then
            return
        end
    end
    Logs.write({ category = "anticheat", event = reason, title = reason, message = detail, actor = src, coalesce = 300 })
end

local function alive(src)
    local last = GetPlayerLastMsg(src)
    return last ~= nil and last < ALIVE_MS
end

local function jitter(ms)
    return ms + math.random(0, math.floor(ms / 3))
end

local function start(src)
    local now = GetGameTimer()
    states[src] = {
        nextPing = now + (cfg.Grace or 60000),
        nextProbe = now + (cfg.Grace or 60000) + jitter(cfg.ProbeEvery or 900000),
        misses = 0,
        probeMisses = 0,
    }
end

RegisterNetEvent("raven_logs:pong", function(nonce, captureState)
    local src = source
    local s = states[src]
    if not s or not s.nonce or nonce ~= s.nonce then
        return
    end
    s.nonce = nil
    s.misses = 0
    local provider = s.pingProvider
    if not provider or provider ~= Media.clientResource() or GetGameTimer() - providerSince < SETTLE_MS then
        s.captureMisses = 0
        return
    end
    if captureState == "started" then
        s.captureMisses = 0
        return
    end
    s.captureMisses = (s.captureMisses or 0) + 1
    if s.captureMisses >= (cfg.Misses or 2) then
        s.captureMisses = 0
        flag(src, "captureStopped", ("%s was %s on the client for %d checks in a row"):format(provider, tostring(captureState), cfg.Misses or 2))
    end
end)

local function probe(src, s)
    s.probing = true
    local sent = GetGameTimer()
    Media.probe(src, function(ok, err)
        s.probing = false
        if states[src] ~= s then
            return
        end
        if ok then
            s.probeMisses, s.missSent = 0, nil
            return
        end
        if err ~= "timeout" or sent < providerSince + SETTLE_MS or not alive(src) then
            return
        end
        local needed = cfg.ProbeMisses or 2
        local since = s.missSent or sent
        s.missSent = sent
        s.probeMisses = s.probeMisses + 1
        local now = GetGameTimer()
        if s.probeMisses >= needed and Media.worksElsewhere(src, since) then
            s.probeMisses, s.missSent = 0, nil
            flag(src, "captureBlocked", "screen capture did not answer while the connection was fine")
        elseif s.probeMisses >= needed + 3 then
            s.probeMisses, s.missSent = 0, nil
        else
            s.nextProbe = now + 60000
        end
    end)
end

CreateThread(function()
    while true do
        Wait(1000)
        local now = GetGameTimer()
        local current = Media.provider()
        if current ~= lastProvider then
            lastProvider = current
            unsettle()
        end
        for src, s in pairs(states) do
            if s.nonce and now >= s.deadline then
                s.nonce = nil
                if alive(src) then
                    s.misses = s.misses + 1
                    if s.misses >= (cfg.Misses or 2) then
                        s.misses = 0
                        flag(src, "logsStopped", ("no answer to %d checks in a row while the connection was fine"):format(cfg.Misses or 2))
                    end
                end
            end
            if not s.nonce and now >= s.nextPing then
                s.nonce = math.random(1, 0x7FFFFFFF)
                s.deadline = now + (cfg.Deadline or 20000)
                s.nextPing = now + jitter(cfg.Interval or 45000)
                s.pingProvider = Media.clientResource()
                TriggerClientEvent("raven_logs:ping", src, s.nonce, s.pingProvider)
            end
            if Media.provider() and not s.probing and now >= s.nextProbe then
                s.nextProbe = now + jitter(cfg.ProbeEvery or 900000)
                probe(src, s)
            end
        end
    end
end)

AddEventHandler("esx:playerLoaded", function(playerId)
    if type(source) == "number" and source > 0 then
        return
    end
    start(playerId)
end)

AddEventHandler("playerDropped", function()
    states[source] = nil
end)

CreateThread(function()
    Wait(5000)
    for _, id in ipairs(GetPlayers()) do
        local src = tonumber(id)
        if not states[src] then
            start(src)
        end
    end
end)

AddEventHandler("playerJoining", function()
    local src = source
    if not People.esx() then
        SetTimeout(120000, function()
            if GetPlayerName(src) and not states[src] then
                start(src)
            end
        end)
    end
end)
