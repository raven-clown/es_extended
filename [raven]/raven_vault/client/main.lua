local Inventory = Config.Inventory
local L = Config.Locale

local openId = nil
local openHeader = nil
local openKey = nil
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

--@ Why a hook of config.functions.client.lua said no
local function refused(why)
    if why then
        Config.Hooks.Notify(L[why] or why, "error", L[why] and why or nil)
    end
end

local notice = RavenNotice.new(L, Config.FrameworkItemLabel)

RegisterNetEvent("raven_vault:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

--@ What cannot go in or out, by vault. An admin may take anything
local blocks = {}

local function blockOf(key, admin)
    if admin then
        local open = { type = "blacklist", list = {} }
        return { items = open, weapons = open, accounts = open }
    end
    if not blocks[key] then
        blocks[key] = RavenStorageRules.block(RavenStorageRules.rules(Config.Vaults[key].rules))
    end
    return blocks[key]
end

local function titled(header, count)
    return count and (header .. "  " .. count) or header
end

local function finish()
    local id, key = openId, openKey
    openId, openKey = nil, nil
    RavenHooks.run("Closed", id, key)
end

local function canSee(cfg)
    return VaultRules.gradeOk(cfg.jobs, job and job.name, job and job.grade)
end

local function build()
    RavenPoints.clear()
    for key, cfg in pairs(Config.Vaults) do
        for index, loc in ipairs(cfg.locations or {}) do
            local object = nil
            if cfg.object and cfg.object.model then
                object = {
                    model = cfg.object.model,
                    heading = loc.heading or cfg.object.heading,
                    offset = cfg.object.offset,
                    ground = cfg.object.ground,
                    collision = cfg.object.collision,
                }
            end
            local ped = nil
            if cfg.ped and cfg.ped.model then
                ped = {
                    model = cfg.ped.model,
                    heading = loc.heading or cfg.ped.heading,
                    offset = cfg.ped.offset,
                    collision = cfg.ped.collision,
                    animation = cfg.ped.animation,
                }
            end
            RavenPoints.add({
                key = key,
                index = index,
                coords = loc.coords,
                radius = loc.radius or 1.5,
                marker = cfg.marker,
                blip = index == 1 and cfg.blip or nil,
                object = object,
                ped = ped,
                title = cfg.title,
                vehicle = false,
                text = L.press_open:format(cfg.label),
                canSee = function()
                    return canSee(cfg)
                end,
            })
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
    if openId or waiting or Inventory.isOpen() then
        return
    end
    local ok, why = RavenHooks.allow("CanOpen", p.key)
    if not ok then
        return refused(why)
    end
    local cfg = Config.Vaults[p.key]
    if cfg.openTime and cfg.openTime > 0 then
        waiting = true
        local done = RavenHooks.ask("Progress", false, cfg.label, cfg.openTime)
        waiting = false
        if not done then
            return
        end
    end
    TriggerServerEvent("raven_vault:open", p.key, p.index)
end)

RegisterNetEvent("raven_vault:opened", function(id, key, snapshot, count, admin, header)
    local cfg = Config.Vaults[key]
    if not cfg then
        return TriggerServerEvent("raven_vault:close")
    end
    openId, openKey = id, key
    openHeader = header or cfg.label
    local ok = Inventory.open({
        id = "vault:" .. id,
        store = snapshot,
        block = blockOf(key, admin),
        title = titled(openHeader, count),
        label = cfg.label,
        icon = cfg.icon or "lucide:vault",
    })
    if not ok then
        openId, openKey = nil, nil
        return TriggerServerEvent("raven_vault:close")
    end
    RavenHooks.run("Opened", id, key)
end)

RegisterNetEvent("raven_vault:update", function(id, snapshot, count)
    if openId == id then
        Inventory.update("vault:" .. id, snapshot, count and titled(openHeader, count) or nil)
    end
end)

RegisterNetEvent("raven_vault:closed", function(reason)
    if openId then
        finish()
        Inventory.close()
    end
    if reason then
        Config.Hooks.Notify(notice.read(reason))
    end
end)

AddEventHandler(Inventory.events.action, function(cid, act, kind, name, amount)
    if openId and cid == "vault:" .. openId then
        local ok, why = RavenHooks.allow("WillMove", act, kind, name, amount, openKey)
        if not ok then
            return refused(why)
        end
        TriggerServerEvent("raven_vault:action", act, kind, name, amount)
    end
end)

AddEventHandler(Inventory.events.closed, function(cid)
    if openId and cid == "vault:" .. openId then
        finish()
        TriggerServerEvent("raven_vault:close")
    end
end)
