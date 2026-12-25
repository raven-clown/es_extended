MedicDesk = {}

--@ Places where a player treats themself while no medic is on duty, for cash

local Desk, Down, Medics, Cases, Fees = MedicDesk, MedicDown, MedicMedics, MedicCases, MedicFees

local features <const>, settings <const> = Medics.book.features, Medics.book.settings
local LAG <const> = 250

--@ { [playerId] = token }
local busy = {}

---@return boolean ok, string|nil why
local function possible(player)
    local rule, playerId = settings.desk, player.source
    local at, ped = Down.coords(playerId), GetPlayerPed(playerId)
    if not features.desk or Down.of(playerId) or not at then
        return false, "not_now"
    elseif Medics.count() > 0 then
        return false, "medic_here"
    end
    local there = false
    for _, point in ipairs(rule.points) do
        there = there or #(at - vector3(point.x, point.y, point.z)) <= point.radius + settings.slack
    end
    if not there then
        return false, "too_far"
    elseif GetEntityHealth(ped) >= GetEntityMaxHealth(ped) then
        return false, "not_hurt"
    elseif player.money(settings.money.cash) < rule.price then
        return false, "no_money"
    end
    return true
end

function Desk.run(playerId)
    local player, rule = Config.FrameworkPlayer(playerId), settings.desk
    if not player or busy[playerId] then
        return false, "busy"
    end
    local ok, why = possible(player)
    if not ok then
        return false, why, why == "no_money" and rule.price or nil
    end
    local token, ms = {}, math.floor(rule.seconds * 1000)
    busy[playerId] = token
    TriggerClientEvent("raven_ambulance:work", playerId, 0, ms)
    SetTimeout(ms + LAG, function()
        if busy[playerId] ~= token then
            return
        end
        busy[playerId] = nil
        player = Config.FrameworkPlayer(playerId)
        ok, why = player ~= nil, nil
        if ok then
            ok, why = possible(player)
        end
        if not ok then
            if player then
                Config.FrameworkNotify(playerId, why, "error", why == "no_money" and rule.price or nil)
            end
            return
        end
        local at, now = Down.coords(playerId), os.time()
        TriggerClientEvent("raven_ambulance:heal", playerId, rule.health)
        --@ Cash, also with bills: it is taken as soon as the case is written
        Cases.close(player.identifier, nil, {
            id = Cases.number(), how = MedicWire.END.desk, patient = player.identifier, patientName = player.name(), since = now, ended = now, x = at.x, y = at.y, z = at.z, fee = rule.price,
            step = rule.price > 0 and Fees.CASH or Fees.DONE,
        })
        Config.FrameworkNotify(playerId, "done_desk", "success")
    end)
    return true
end

function Desk.stop(playerId)
    if busy[playerId] then
        busy[playerId] = nil
        return true
    end
end

Desk.leave = Desk.stop

return Desk
