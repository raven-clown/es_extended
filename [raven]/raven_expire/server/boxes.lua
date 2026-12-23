local Ledger = ExpireLedger

local lastUse = {}

local function carryCheck(playerId, player, rewards)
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
        if count > 0 and not player.canCarry(name, count) then
            return false
        end
    end
    return not player.canCarryAll or player.canCarryAll(need)
end

local function give(playerId, player, r)
    if r.type == "item" then
        local count = math.max(1, math.floor(tonumber(r.count) or 1))
        if r.time ~= nil then
            return Expire.giveItem(playerId, r.name, count, r.time)
        end
        if not player.canCarry(r.name, count) then
            return false
        end
        return player.addItem(r.name, count) == true
    end
    if r.type == "weapon" then
        local ammo = math.max(0, math.floor(tonumber(r.ammo) or 0))
        if r.time ~= nil then
            return Expire.giveWeapon(playerId, r.name, ammo, r.time)
        end
        if player.hasWeapon(string.upper(r.name)) then
            return false
        end
        player.addWeapon(string.upper(r.name), ammo)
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
    local player = Config.FrameworkPlayer(playerId)
    if not player then
        return
    end
    if type(rewards) ~= "table" or #rewards == 0 then
        return Expire.notify(playerId, "box_unknown", "error")
    end
    if player.count(box) < 1 then
        return
    end
    local may, why = RavenHooks.allow("WillOpenBox", playerId, box, rewards)
    if not may then
        return why and Expire.notify(playerId, why, "error")
    end
    --@ The hook may have waited, and the box may be gone
    if player.count(box) < 1 then
        return
    end
    if not carryCheck(playerId, player, rewards) then
        return Expire.notify(playerId, "box_failed", "error")
    end

    player.removeItem(box, 1)

    local given, failed = 0, {}
    for _, r in ipairs(rewards) do
        local ok, result = pcall(give, playerId, player, r)
        if ok and result then
            given = given + 1
        else
            failed[#failed + 1] = r.type .. ":" .. tostring(r.name)
        end
    end

    if given == 0 then
        player.addItem(box, 1, "Refund: box failed", true)
        Expire.notify(playerId, "box_failed", "error")
    elseif #failed > 0 then
        Expire.notify(playerId, "box_partly", "error")
    end

    RavenHooks.run("OnBoxOpened", playerId, box, rewards)
    Expire.log("Box", ("%s [%d] opened %s, %d/%d given%s"):format(
        player.name(), playerId, box, given, #rewards,
        #failed > 0 and (", failed: " .. table.concat(failed, ", ")) or ""), playerId)
end

for box in pairs(Config.Boxes) do
    Config.FrameworkUsable(box, function(playerId)
        open(playerId, box)
    end)
end

AddEventHandler("playerDropped", function()
    lastUse[source] = nil
end)
