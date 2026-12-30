MedicService = {}

--@ Calls and messages to the number of the medics. Somebody who is down has their case already or gets it now, as if they had pressed the
--@ button. Anybody else is a case at the place they called from, one for each caller

local Service, Medics, Down, Calls, Dispatch = MedicService, MedicMedics, MedicDown, MedicCalls, MedicDispatch

local features <const>, rule <const> = Medics.book.features, Medics.book.settings.calls.phone
local on <const> = features.dispatch and features.dispatch.service and rule.service ~= nil

--@ { [request of the phone] = case }
local refs = {}

local function ofDown(playerId, down, request)
    if Dispatch.of(down.id) then
        return down.id
    elseif not request.coords then
        return false, "coords is no place"
    end
    local ok, why = Calls.medic(playerId)
    if not ok then
        return false, why
    end
    return Dispatch.of(down.id) and down.id or false, "case_gone"
end

local function ofCaller(player, request)
    local at = request.coords
    local x, y, z
    if at then
        x, y, z = tonumber(at.x), tonumber(at.y), tonumber(at.z)
    end
    if not x or not y or not z then
        return false, "coords is no place"
    end
    return Dispatch.help({
        caller = player and player.identifier or nil, hidden = request.name == nil, name = MedicBook.cut(tostring(request.name or ""), 60),
        phone = request.phone and MedicBook.cut(tostring(request.phone), 24) or nil, coords = { x = x, y = y, z = z }, bucket = tonumber(request.bucket), seconds = rule.seconds,
    })
end

---@param request table { ref, playerId, name, phone, coords, bucket }, without a name it is somebody who hides theirs
---@return integer|false id
---@return integer[]|string|nil crew the player ids of who goes there already, or why not
function Service.open(request)
    if not on then
        return false, "the feature dispatch is off"
    elseif type(request) ~= "table" then
        return false, "there is no request"
    end
    local ref = request.ref
    local case = ref ~= nil and refs[ref] or nil
    if not case or not Dispatch.of(case) then
        local playerId = math.tointeger(tonumber(request.playerId))
        local player = playerId and Config.FrameworkPlayer(playerId) or nil
        local down, why = player and Down.of(playerId), nil
        if down then
            case, why = ofDown(playerId, down, request)
        else
            case, why = ofCaller(player, request)
        end
        if not case then
            return false, why
        end
        for other, id in pairs(refs) do
            if not Dispatch.of(id) then
                refs[other] = nil
            end
        end
        if ref ~= nil then
            refs[ref] = case
            Dispatch.asked(case)
        end
    end
    return case, Dispatch.public(Dispatch.of(case)).medics
end

if on and Config.EventRoute.serviceCalled then
    AddEventHandler(Config.EventRoute.serviceCalled, function(playerId, service, call)
        call = type(call) == "table" and call or {}
        --@ With a request the phone opens the case itself, so a message about the same thing is the same case. Where it does not tell the
        --@ place of a caller, there is none
        if service ~= rule.service or call.request or call.located == false then
            return
        end
        playerId = tonumber(playerId)
        local player, at = Config.FrameworkPlayer(playerId), Down.coords(playerId)
        if not player or not at then
            return
        end
        Service.open({
            playerId = playerId, name = not call.hidden and player.name() or nil, phone = not call.hidden and call.number or nil, coords = at, bucket = GetPlayerRoutingBucket(playerId),
        })
    end)
end

return Service
