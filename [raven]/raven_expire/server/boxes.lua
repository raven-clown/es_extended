local ESX = exports.raven_core:getSharedObject()
local L = Config.Locale
local Ledger = ExpireLedger

local lastUse = {}

local function carryCheck(playerId, xPlayer, rewards)
    local p = Expire.player(playerId)
    local need = {}
    for _, r in ipairs(rewards) do
        if r.type == "item" then
            local count = math.max(1, math.floor(tonumber(r.count) or 1))
            if r.time ~= nil then
                local cfg = Expire.items[r.name]
                if not cfg or not ExpireTime.seconds(r.time) then
                    return false
                end
                if cfg.mode == "pass" then
                    local held = p and p.item[r.name] and Ledger.total(p.item[r.name]) > 0
                    count = held and 0 or 1
                end
            end
            need[r.name] = (need[r.name] or 0) + count
        elseif r.type == "weapon" then
            if r.time ~= nil and (not Expire.weapons[string.upper(r.name)] or not ExpireTime.seconds(r.time)) then
                return false
            end
        elseif r.type == "vehicle" then
            if GetResourceState("raven_garage") ~= "started" or (r.time ~= nil and not ExpireTime.seconds(r.time)) then
                return false
            end
        else
            return false
        end
    end
    for name, count in pairs(need) do
        if count > 0 and not xPlayer.canCarryItem(name, count) then
            return false
        end
    end
    return true
end

local function give(playerId, xPlayer, r)
    if r.type == "item" then
        local count = math.max(1, math.floor(tonumber(r.count) or 1))
        if r.time ~= nil then
            return Expire.giveItem(playerId, r.name, count, r.time)
        end
        if not xPlayer.canCarryItem(r.name, count) then
            return false
        end
        return xPlayer.addInventoryItem(r.name, count) == true
    end
    if r.type == "weapon" then
        local ammo = math.max(0, math.floor(tonumber(r.ammo) or 0))
        if r.time ~= nil then
            return Expire.giveWeapon(playerId, r.name, ammo, r.time)
        end
        if xPlayer.hasWeapon(string.upper(r.name)) then
            return false
        end
        xPlayer.addWeapon(string.upper(r.name), ammo)
        return true
    end
    return Expire.giveVehicle(playerId, r.name, r.vtype, r.time, r.garage) ~= nil
end

local function open(playerId, box)
    local t = GetGameTimer()
    if lastUse[playerId] and t - lastUse[playerId] < 1000 then
        return
    end
    lastUse[playerId] = t

    local rewards = Config.Boxes[box]
    local xPlayer = ESX.GetPlayerFromId(playerId)
    if not xPlayer then
        return
    end
    if type(rewards) ~= "table" or #rewards == 0 then
        return Expire.notify(playerId, L.box_unknown, "error")
    end
    local owned = xPlayer.getInventoryItem(box)
    if not owned or owned.count < 1 then
        return
    end
    if not carryCheck(playerId, xPlayer, rewards) then
        return Expire.notify(playerId, L.box_failed, "error")
    end

    xPlayer.removeInventoryItem(box, 1)

    local given, failed = 0, {}
    for _, r in ipairs(rewards) do
        local ok, result = pcall(give, playerId, xPlayer, r)
        if ok and result then
            given = given + 1
        else
            failed[#failed + 1] = r.type .. ":" .. tostring(r.name)
        end
    end

    if given == 0 then
        xPlayer.addInventoryItem(box, 1, "Refund: box failed", true)
        Expire.notify(playerId, L.box_failed, "error")
    elseif #failed > 0 then
        Expire.notify(playerId, L.box_partly, "error")
    end

    pcall(Config.Hooks.OnBoxOpened, playerId, box, rewards)
    Expire.log("Box", ("%s [%d] opened %s, %d/%d given%s"):format(
        xPlayer.getName(), playerId, box, given, #rewards,
        #failed > 0 and (", failed: " .. table.concat(failed, ", ")) or ""))
end

for box in pairs(Config.Boxes) do
    ESX.RegisterUsableItem(box, function(playerId)
        open(playerId, box)
    end)
end

AddEventHandler("playerDropped", function()
    lastUse[source] = nil
end)
