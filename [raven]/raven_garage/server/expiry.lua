local ESX = exports.es_extended:getSharedObject()
local L = Config.Locale
local busy = Vehicles.busy
local Route = VaultRoute

Expiry = {}

local function now()
    return os.time()
end

local function started(resource)
    return GetResourceState(resource) == "started"
end

local function log(title, message)
    pcall(ESX.DiscordLog, Config.LogName, title, "default", message)
end

local function message(identifier, text, kind)
    Vehicles.tell(identifier, "esx:showNotification", text, kind or "info")
end

local function title(row)
    return row.name or row.plate
end

function Expiry.isShell(row)
    return row ~= nil and row.expires ~= nil and row.expires <= now()
end

local function trunkState()
    local state = GetResourceState("raven_trunk")
    if state == "started" then
        return "up"
    end
    return state == "missing" and "none" or "down"
end

local function trunkEmpty(plate)
    local state = trunkState()
    if state ~= "up" then
        return state == "none"
    end
    local ok, empty = pcall(exports.raven_trunk.isEmpty, exports.raven_trunk, plate)
    return ok and empty == true
end

local function putBack(plate, left)
    local lost = {}
    local function add(kind, name, amount, extra)
        while amount > 0 do
            local part = math.min(amount, 2147483647)
            local ok, done = pcall(exports.raven_trunk.addItem, exports.raven_trunk, plate, kind, name, part, extra)
            if not ok or done == false then
                lost[#lost + 1] = { kind = kind, name = name, amount = amount, extra = extra }
                return
            end
            amount = amount - part
        end
    end
    for name, count in pairs(left.items) do
        add("items", name, count)
    end
    for name, amount in pairs(left.accounts) do
        add("accounts", name, amount)
    end
    for name, list in pairs(left.weapons) do
        for _, w in ipairs(list) do
            add("weapon", name, 1, w)
        end
    end
    if #lost > 0 then
        print(("^1[raven_garage] could not put back trunk items of %s: %s^7"):format(plate, json.encode(lost)))
        log("Expired trunk lost", ("%s: %s"):format(plate, json.encode(lost)))
    end
    return #lost
end

local function toVault(row)
    if not started("raven_vault") or not started("raven_trunk") then
        return 0, 0
    end
    local okId, id = pcall(exports.raven_vault.personalId, exports.raven_vault, row.owner, "personal")
    if not okId or type(id) ~= "string" then
        return 0, 0
    end
    local okVault, vault = pcall(exports.raven_vault.getVault, exports.raven_vault, id)
    if not okVault or type(vault) ~= "table" then
        return 0, 0
    end
    local contents = exports.raven_trunk:takeAll(row.plate)
    if not contents then
        return 0, 0
    end
    local okRoute, left = pcall(Route.route, contents, function(kind, name, amount, extra)
        local ok, done = pcall(function()
            if not exports.raven_vault:fits(id, kind, name, amount, "personal") then
                return false
            end
            return exports.raven_vault:addItem(id, kind, name, amount, extra) == true
        end)
        return ok and done == true
    end)
    if not okRoute then
        print(("^1[raven_garage] routing trunk of %s failed: %s^7"):format(row.plate, tostring(left)))
        left = contents
    end
    local lost = putBack(row.plate, left)
    local moved = Route.count(contents) - Route.count(left)
    if moved > 0 then
        log("Expired trunk", ("%s: %d entries moved to vault %s"):format(row.plate, moved, id))
    end
    return moved, lost
end

local function delete(row, reason)
    if started("raven_trunk") then
        local ok, wiped = pcall(exports.raven_trunk.wipe, exports.raven_trunk, row.plate)
        if not ok or wiped == false then
            return
        end
    end
    local owner = row.owner
    Vehicles.remove(row.plate, { reason = "expired", detail = Config.ExpiredTrunk == "delete" and "trunk=wiped" or nil })
    message(owner, reason:format(title(row), row.plate), "error")
    TriggerEvent("raven_garage:expired", row.plate, owner)
    log("Expired", ("%s owned by %s was removed"):format(row.plate, tostring(owner)))
end

function Expiry.expire(plate)
    if busy[plate] then
        return
    end
    busy[plate] = true
    local ok, err = pcall(function()
        local row = Vehicles.find(plate)
        if not row then
            Timers[plate] = nil
            return
        end
        if not Expiry.isShell(row) then
            Vehicles.track(row)
            return
        end
        local t = Timers[plate] or {}
        local first = not t.shell
        if first then
            Vehicles.despawn(row.plate)
            Vehicles.forget(row.plate)
        end

        local moved, lost = 0, 0
        if first and Config.ExpiredTrunk == "vault" then
            moved, lost = toVault(row)
            if moved > 0 then
                message(row.owner, L.shell_vault:format(title(row)), "success")
            end
        end
        if first and History.once("expired|" .. row.plate .. "|" .. tostring(row.expires)) then
            local detail = History.place(row.pound and ("pound " .. row.pound) or row.parking or Config.DefaultGarage, nil, nil)
            if moved > 0 then
                detail = detail .. ";vault=" .. moved
            end
            if lost > 0 then
                detail = detail .. ";lost=" .. lost
            end
            History.add(row, "expired", { reason = "time", detail = detail, prev = row.expires and tostring(row.expires) or nil })
        end
        if (Config.ExpiredTrunk == "delete" and trunkState() ~= "down") or trunkEmpty(row.plate) then
            return delete(row, first and L.vehicle_expired or L.shell_cleared)
        end

        if first then
            local garage = row.parking or Config.DefaultGarage
            row.stored, row.pound, row.parking = true, nil, garage
            Vehicles.save(row, { "stored", "pound", "parking" })
            t.expires, t.shell = row.expires, true
            Timers[plate] = t
            message(row.owner, L.shell_waiting:format(title(row), row.plate, garage), "error")
            Vehicles.tell(row.owner, "raven_garage:changed")
            log("Expired", ("%s owned by %s is now a shell at %s"):format(row.plate, tostring(row.owner), garage))
        end
    end)
    busy[plate] = nil
    if not ok then
        print(("^1[raven_garage] expiry of %s failed: %s^7"):format(plate, tostring(err)))
    end
end

AddEventHandler("raven_trunk:moved", function(_, plate, act)
    local t = Timers[plate]
    if act == "take" and t and t.shell and trunkEmpty(plate) then
        SetTimeout(500, function()
            Expiry.expire(plate)
        end)
    end
end)

local recheck = false

local function recheckShells()
    recheck = true
end

AddEventHandler("onResourceStart", function(resource)
    if resource == "raven_trunk" then
        SetTimeout(2000, recheckShells)
    end
end)

exports("isShell", function(plate)
    plate = Vehicles.plate(plate)
    local t = plate and Timers[plate]
    return t ~= nil and t.expires ~= nil and t.expires <= now()
end)

CreateThread(function()
    local lastShells = GetGameTimer()
    while true do
        Wait(Config.ExpirySweep)
        local shells = recheck or GetGameTimer() - lastShells > 1800000
        if shells then
            lastShells = GetGameTimer()
        end
        recheck = false
        local t, due = now(), {}
        for plate, timer in pairs(Timers) do
            if timer.rentUntil and timer.rentUntil <= t then
                due[#due + 1] = { plate, "rent" }
            elseif timer.expires and timer.expires <= t and (shells or not timer.shell) then
                due[#due + 1] = { plate, "expire" }
            end
        end
        for i = 1, #due do
            if due[i][2] == "rent" then
                Rentals.finish(due[i][1], "time")
            else
                Expiry.expire(due[i][1])
            end
            if i % 20 == 0 then
                Wait(0)
            end
        end
    end
end)
