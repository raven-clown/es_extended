if not Config.Deaths then
    return
end

local L = Config.Labels
local weapons
local last = {}
local pending = {}
--@ Dead and already logged: the next death counts once they were seen alive again
local down = {}
Deaths = {}

local function isDown(src)
    local ped = GetPlayerPed(src)
    return ped ~= nil and ped ~= 0 and GetEntityHealth(ped) <= (Config.DeadHealth or 0)
end

local function untilAlive(src)
    SetTimeout(1000, function()
        if not down[src] then
            return
        end
        if isDown(src) then
            untilAlive(src)
        else
            down[src] = nil
        end
    end)
end

local function weaponName(hash)
    if not weapons then
        weapons = {}
        for h, w in pairs(Config.FrameworkWeapons() or {}) do
            local key = tonumber(h)
            if key and type(w) == "table" then
                weapons[key & 0xFFFFFFFF] = w.label or w.name
            end
        end
    end
    if not hash or hash == 0 then
        return "-"
    end
    return weapons[hash & 0xFFFFFFFF] or ("0x%08X"):format(hash & 0xFFFFFFFF)
end

local function killerOf(ped)
    local entity = GetPedSourceOfDeath(ped)
    if not entity or entity == 0 or entity == ped then
        return nil, entity
    end
    local kind = GetEntityType(entity)
    if kind == 2 then
        entity = GetPedInVehicleSeat(entity, -1)
        if not entity or entity == 0 then
            return nil, entity
        end
    elseif kind ~= 1 then
        return nil, entity
    end
    local owner = NetworkGetEntityOwner(entity)
    if owner and owner > 0 and GetPlayerPed(owner) == entity then
        return owner, entity
    end
    return nil, entity
end

local function check(src, tries)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then
        return
    end
    if GetEntityHealth(ped) > (Config.DeadHealth or 0) then
        if tries > 0 then
            SetTimeout(750, function()
                if pending[src] then
                    check(src, tries - 1)
                end
            end)
        else
            pending[src] = nil
        end
        return
    end
    pending[src] = nil
    if down[src] then
        return
    end
    down[src] = true
    untilAlive(src)
    local killer, entity = killerOf(ped)
    local cause = weaponName(GetPedCauseOfDeath(ped))
    local at = GetEntityCoords(ped)
    local who = { src = src, name = GetPlayerName(src), weapon = cause, coords = at }
    if killer then
        local from = GetEntityCoords(entity)
        who.killer = GetPlayerName(killer) or tostring(killer)
        Logs.write(LogExternal.builtin("death", {
            category = "death",
            event = "killed",
            title = L.killedBy:format(who.killer, cause, #(at - from)),
            actor = src,
            target = killer,
            data = { weapon = cause, distance = math.floor(#(at - from) * 10 + 0.5) / 10 },
        }, who))
    else
        Logs.write(LogExternal.builtin("death", {
            category = "death",
            event = "died",
            title = L.died:format(cause),
            actor = src,
            data = { weapon = cause },
        }, who))
    end
end

---Called by main.lua before it forgets a player who is leaving, while the death can still be read.
function Deaths.leaving(src)
    if pending[src] then
        pending[src] = nil
        check(src, 0)
    end
end

RegisterNetEvent(Config.EventRoute.playerDeath, function()
    local src = source
    if type(src) ~= "number" or src <= 0 then
        return
    end
    local now = GetGameTimer()
    if (last[src] or 0) > now then
        return
    end
    last[src] = now + 5000
    pending[src] = true
    SetTimeout(250, function()
        if pending[src] then
            check(src, 2)
        end
    end)
end)

AddEventHandler("playerDropped", function()
    last[source], down[source] = nil, nil
end)
