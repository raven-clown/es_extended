local Inventory = Config.Inventory
local L = Config.Locale

local openId = nil
local openHeader = nil
local job = nil

if Config.Hooks.ShowText then
    RavenPoints.showText = Config.Hooks.ShowText
end
if Config.Hooks.HideText then
    RavenPoints.hideText = Config.Hooks.HideText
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
            RavenPoints.add({
                key = key,
                index = index,
                coords = loc.coords,
                radius = loc.radius or 1.5,
                marker = cfg.marker,
                blip = index == 1 and cfg.blip or nil,
                object = object,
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
    if openId or Inventory.isOpen() or Config.Hooks.CanOpen(p.key) == false then
        return
    end
    TriggerServerEvent("raven_vault:open", p.key, p.index)
end)

RegisterNetEvent("raven_vault:opened", function(id, snapshot, block, title, label, icon, header)
    openId = id
    openHeader = header or label
    local ok = Inventory.open({
        id = "vault:" .. id,
        store = snapshot,
        block = block,
        title = title,
        label = label,
        icon = icon or "lucide:vault",
    })
    if not ok then
        openId = nil
        TriggerServerEvent("raven_vault:close")
    end
end)

RegisterNetEvent("raven_vault:update", function(id, snapshot, count)
    if openId == id then
        Inventory.update("vault:" .. id, snapshot, count and (openHeader .. "  " .. count) or nil)
    end
end)

RegisterNetEvent("raven_vault:closed", function(reason)
    if openId then
        openId = nil
        Inventory.close()
    end
    if reason then
        Config.FrameworkNotify(reason, "error")
    end
end)

AddEventHandler(Inventory.events.action, function(cid, act, kind, name, amount)
    if openId and cid == "vault:" .. openId then
        TriggerServerEvent("raven_vault:action", act, kind, name, amount)
    end
end)

AddEventHandler(Inventory.events.closed, function(cid)
    if openId and cid == "vault:" .. openId then
        openId = nil
        TriggerServerEvent("raven_vault:close")
    end
end)
