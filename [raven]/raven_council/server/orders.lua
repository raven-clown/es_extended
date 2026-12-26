CouncilOrders = {}

--@ Giving, changing and ending community service. With by it is a player who has to be allowed to, without it a script.
--@ Hooks and the database can take a while, so every rule is looked at again after them

local Orders, Rules, Services = CouncilOrders, CouncilRules, CouncilServices

local settings <const>, features <const> = Council.book.settings, Council.book.features
local limits <const> = settings.service

local function close(one, other)
    local a, b = GetPlayerPed(one), GetPlayerPed(other)
    if a == 0 or b == 0 or GetPlayerRoutingBucket(one) ~= GetPlayerRoutingBucket(other) then
        return false
    end
    return #(GetEntityCoords(a) - GetEntityCoords(b)) <= limits.near
end
Orders.close = close

---@return boolean ok, string|nil why
local function allowed(by, right, feature)
    if by == nil then
        return true
    elseif not feature then
        return false, "not_now"
    end
    return Council.may(by, right)
end

---@return table order { by, byName }
local function signed(by)
    local player = by and Config.FrameworkPlayer(by)
    return player and { by = player.identifier, byName = CouncilBook.line(player.name(), 50) } or {}
end

local function tell(by, key, ...)
    if by then
        Config.FrameworkNotify(by, key, "success", ...)
    end
end

--@ What a player is held to when they give it to this one
local function reachable(by, targetId)
    if not targetId then
        return false, "no_player"
    elseif targetId == by then
        return false, "not_self"
    elseif not (features.service and features.service.id) and not close(by, targetId) then
        return false, "too_far"
    elseif not limits.down and Config.IsDown(targetId) then
        return false, "is_down"
    end
    return true
end

--@ The name of somebody a player wants to give it to
---@return string|nil name, string|nil why
function Orders.who(by, targetId)
    local ok, why = allowed(by, "give", features.service)
    if not ok then
        return nil, why
    end
    local player = Config.FrameworkPlayer(math.tointeger(targetId))
    if not player then
        return nil, "no_player"
    end
    ok, why = reachable(by, player.source)
    if not ok then
        return nil, why
    elseif Services.of(player.identifier) then
        return nil, "has_service"
    end
    return player.name()
end

---@param by integer|nil
---@param target integer|string a player id, a script can also use the identifier of somebody who is away
---@param place string|nil name of a place, any of them without it
---@return boolean done, string|nil why, any value
function Orders.give(by, target, count, reason, place)
    if not Services.ready() then
        return false, "not_ready"
    end
    local ok, why = allowed(by, "give", features.service)
    if not ok then
        return false, why
    elseif #settings.order == 0 or place ~= nil and not settings.places[place] then
        return false, "bad_place"
    end
    count = Rules.count(count, limits.least, limits.most)
    if not count then
        return false, "bad_count", limits.least, limits.most
    end
    reason = type(reason) == "string" and CouncilBook.line(reason, limits.reason.most) or ""
    if (utf8.len(reason) or 0) < limits.reason.least then
        return false, "no_reason"
    end

    local identifier, name = target, nil
    if type(target) ~= "string" then
        local player = Config.FrameworkPlayer(math.tointeger(tonumber(target)))
        identifier = player and player.identifier
    elseif target == "" then
        identifier = nil
    end
    if not identifier then
        return false, "no_player"
    end

    --@ Where they are now, they can come and go while this waits
    local player
    local function check()
        player = Config.FrameworkPlayerOf(identifier)
        if by then
            local may, no = allowed(by, "give", features.service)
            if may then
                may, no = reachable(by, player and player.source)
            end
            if not may then
                return no
            end
        end
        return Services.of(identifier) and "has_service" or nil
    end

    why = check()
    if why then
        return false, why
    elseif not player then
        local found
        found, name = pcall(Config.DatabaseName, identifier)
        if not found then
            return false, "not_now"
        elseif not name then
            return false, "no_player"
        end
    end
    place = place or settings.order[math.random(#settings.order)]
    name = CouncilBook.line(player and player.name() or name, 50)
    local able, no = RavenHooks.allow("WillGive", by, { identifier = identifier, name = name, playerId = player and player.source }, count, reason, place)
    why = not able and (no or "not_now") or check()
    if why then
        return false, why
    end
    Services.give({ identifier = identifier, name = name, playerId = player and player.source }, count, reason, place, signed(by))
    tell(by, "given", name, count)
    return true
end

--@ The rules for touching a service that goes on
local function touch(by, id, right, feature)
    local ok, why = allowed(by, right, feature)
    if not ok then
        return nil, why
    end
    local service = Services.get(id)
    if not service then
        return nil, "no_service"
    elseif by and Rules.same(Config.FrameworkPlayer(by).identifier, service.identifier) then
        return nil, "not_self"
    end
    return service
end

---@param id integer the number of the service, so an old menu never ends a new one
---@return boolean done, string|nil why
function Orders.cancel(by, id)
    local service, why = touch(by, id, "cancel", features.cancel)
    if not service then
        return false, why
    end
    local able, no = RavenHooks.allow("WillChange", by, Services.public(service), -Services.left(service))
    if not able then
        return false, no or "not_now"
    end
    service, why = touch(by, id, "cancel", features.cancel)
    if not service then
        return false, why
    end
    Services.cancel(service, signed(by))
    tell(by, "cancelled", service.name)
    return true
end

--@ Adds tasks, or takes some off with a count below 0. All of them is ending it
---@return boolean done, string|nil why, any value
function Orders.change(by, id, count)
    count = Rules.count(count, -limits.most, limits.most)
    if not count or count == 0 then
        return false, "bad_count", 1, limits.most
    end
    local service, why = touch(by, id, "change", features.change)
    if not service then
        return false, why
    end
    local function check()
        local left = Services.left(service)
        if left + count > limits.most then
            return "is_full"
        elseif left + count <= 0 then
            return "all"
        end
    end
    why = check()
    if not why then
        local able, no = RavenHooks.allow("WillChange", by, Services.public(service), count)
        if not able then
            return false, no or "not_now"
        end
        service, why = touch(by, id, "change", features.change)
        if not service then
            return false, why
        end
        why = check()
    end
    if why == "all" then
        return Orders.cancel(by, id)
    elseif why then
        return false, why
    end
    Services.change(service, count, signed(by))
    tell(by, count > 0 and "added" or "removed", service.name, math.abs(count), Services.left(service))
    return true
end

return Orders
