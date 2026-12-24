local Inventory = Config.Inventory
local L = Config.Locale
local kinds = Screen.kinds

local waiting = false
local job = nil

RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
RavenPoints.entered = Config.Hooks.EnteredPoint
RavenPoints.exited = Config.Hooks.ExitedPoint

RavenPoints.whileDead = Config.UseWhileDead == true

RavenPoints.spawned = function(...)
    RavenHooks.run("PropSpawned", ...)
end

RavenPoints.removed = function(...)
    RavenHooks.run("PropRemoved", ...)
end

RegisterNetEvent("raven_vault:notify", function(...)
    Screen.say(...)
end)

local Invite = Config.Invite or {}
local command = Invite.command ~= "" and Invite.command or nil
local answerUntil = 0

local function accept()
    if GetGameTimer() < answerUntil then
        answerUntil = 0
        TriggerServerEvent("raven_vault:accept")
    end
end

if command then
    RegisterCommand(command, accept, false)
    if Invite.key and Invite.key ~= "" then
        RegisterKeyMapping(command, L.accept_vault, "keyboard", Invite.key)
    end
end

--@ name is what the owner called the vault
RegisterNetEvent("raven_vault:invited", function(key, from, name)
    local cfg = Config.Vaults[key]
    if not cfg then
        return
    end
    local seconds = tonumber(Invite.seconds) or 20
    answerUntil = GetGameTimer() + seconds * 1000
    local how = Invite.key and Invite.key ~= "" and ("[%s]"):format(Invite.key) or "/" .. (command or "")
    local text = L.invited:format(from, name or cfg.label, how)
    if Config.Hooks.Invited then
        Config.Hooks.Invited(text, seconds, accept)
    else
        Config.Hooks.Notify(text, "info", "invited")
    end
end)

local function gradeOk(jobs)
    return VaultRules.gradeOk(jobs, job and job.name, job and job.grade)
end

--@ True when a place has a vault for the job of the player
local function hasAny(keys)
    for _, key in ipairs(keys) do
        if gradeOk(Config.Vaults[key].jobs) then
            return true
        end
    end
    return false
end

--@ look is where the prop, ped, marker and blip are written, at the place itself
local function add(point, look, at, blip)
    local function placed(cfg)
        return cfg and cfg.model and {
            model = cfg.model,
            heading = at.heading or cfg.heading,
            offset = cfg.offset,
            ground = cfg.ground,
            collision = cfg.collision,
            animation = cfg.animation,
        } or nil
    end
    point.coords = at.coords
    point.radius = at.radius or 1.5
    point.marker = look.marker
    point.blip = blip and look.blip or nil
    point.object = placed(look.object)
    point.ped = placed(look.ped)
    point.title = look.title
    point.vehicle = false
    point.text = L.press_open:format(point.name)
    RavenPoints.add(point)
end

--@ The vaults a place opens, without names that are not in Config.Vaults
local function known(first, more)
    local out = { first }
    for _, key in ipairs(more or {}) do
        if Config.Vaults[key] then
            out[#out + 1] = key
        end
    end
    return out
end

local function build()
    RavenPoints.clear()
    for key, cfg in pairs(Config.Vaults) do
        for index, at in ipairs(cfg.locations or {}) do
            local keys = known(key, at.vaults)
            add({
                key = key,
                index = index,
                name = cfg.label,
                openTime = cfg.openTime,
                --@ A place with one plain vault opens it, the others may have a list to show
                where = Inventory.picker and (#keys > 1 or kinds[key].kept or kinds[key].group) and key or nil,
                canSee = function()
                    return hasAny(keys)
                end,
            }, cfg, at, index == 1)
        end
    end
    for index, at in ipairs(Inventory.picker and Config.Points or {}) do
        local keys = known(nil, at.vaults)
        if keys[1] then
            add({
                key = "point_" .. index,
                index = index,
                name = at.label or Config.Vaults[keys[1]].label,
                openTime = at.openTime,
                where = false,
                canSee = function()
                    return gradeOk(at.jobs) and hasAny(keys)
                end,
            }, at, at, true)
        end
    end
    RavenPoints.refreshBlips()
end

local function start()
    job = Config.FrameworkJob()
    build()
end

RegisterNetEvent(Config.EventRoute.playerLoaded, function(data)
    job = Config.FrameworkJob(data and data.job)
    build()
end)

RegisterNetEvent(Config.EventRoute.setJob, function(newJob)
    job = Config.FrameworkJob(newJob)
    RavenPoints.refreshBlips()
end)

AddEventHandler("onClientResourceStart", function(name)
    if name == GetCurrentResourceName() and Config.FrameworkLoaded() then
        start()
    end
end)

RavenPoints.input(Config.Interact.command, L.open, Config.Interact.key, function(p)
    if waiting or Screen.busy() or Inventory.isOpen() then
        return
    end
    local ok, why = RavenHooks.allow("CanOpen", p.key)
    if not ok then
        return Screen.refused(why)
    end
    if p.openTime and p.openTime > 0 then
        waiting = true
        local done = RavenHooks.ask("Progress", false, p.name, p.openTime)
        waiting = false
        if not done then
            return
        end
    end
    Screen.fresh()
    if p.where == nil then
        TriggerServerEvent("raven_vault:open", p.key, p.index)
    else
        TriggerServerEvent("raven_vault:visit", p.where, p.index)
    end
end)
