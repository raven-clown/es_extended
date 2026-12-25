MedicDesk = {}

--@ Places where a player treats themself while no medic is on duty, for cash

local Desk, Down, Medics, Cases, Fees = MedicDesk, MedicDown, MedicMedics, MedicCases, MedicFees

local features <const>, settings <const> = Medics.book.features, Medics.book.settings
local LAG <const> = 250

--@ { [playerId] = token }
local busy = {}
--@ { [identifier] = case } treated as soon as their cash was taken
local waiting = {}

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
    if not player or busy[playerId] or waiting[player.identifier] then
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
        local at, now, identifier, id = Down.coords(playerId), os.time(), player.identifier, Cases.number()
        local told = false
        local function over()
            if waiting[identifier] == id then
                waiting[identifier] = nil
            end
        end
        local function given(payer)
            over()
            TriggerClientEvent("raven_ambulance:heal", payer.source, rule.health)
            Config.FrameworkNotify(payer.source, "done_desk", "success")
        end
        local free = rule.price <= 0
        waiting[identifier] = not free and id or nil
        --@ Cash, also with bills. They are helped once it was taken
        Cases.close(identifier, nil, {
            id = id, how = MedicWire.END.desk, patient = identifier, patientName = player.name(), since = now, ended = now, x = at.x, y = at.y, z = at.z, fee = rule.price,
            step = free and Fees.DONE or Fees.CASH, given = given, over = over,
            ready = function(payer)
                local still, reason = possible(payer)
                if not still and not told then
                    told = true
                    Config.FrameworkNotify(payer.source, reason, "error", reason == "no_money" and rule.price or nil)
                end
                return still
            end,
        })
        if free then
            given(player)
        end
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
