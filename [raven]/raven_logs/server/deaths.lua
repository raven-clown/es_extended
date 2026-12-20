if not Config.Deaths then
    return
end

local L = Config.Labels
local weapons
local last = {}
local pending = {}
Deaths = {}

local function weaponName(hash)
    if not weapons then
        weapons = {}
        local core = People.esx()
        if core then
            local ok, list = pcall(core.GetWeaponList, true)
            if ok and type(list) == "table" then
                for h, w in pairs(list) do
                    local key = tonumber(h)
                    if key and type(w) == "table" then
                        weapons[key & 0xFFFFFFFF] = w.label or w.name
                    end
                end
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
    local killer, entity = killerOf(ped)
    local cause = weaponName(GetPedCauseOfDeath(ped))
    if killer then
        local a, b = GetEntityCoords(ped), GetEntityCoords(entity)
        Logs.write({
            category = "death",
            event = "killed",
            title = L.killedBy:format(GetPlayerName(killer) or killer, cause, #(a - b)),
            actor = src,
            target = killer,
            data = { weapon = cause, distance = math.floor(#(a - b) * 10 + 0.5) / 10 },
        })
    else
        Logs.write({
            category = "death",
            event = "died",
            title = L.died:format(cause),
            actor = src,
            data = { weapon = cause },
        })
    end
end

---Called by main.lua before it forgets a player who is leaving, while the death can still be read.
function Deaths.leaving(src)
    if pending[src] then
        pending[src] = nil
        check(src, 0)
    end
end

RegisterNetEvent("esx:onPlayerDeath", function()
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
    last[source] = nil
end)
