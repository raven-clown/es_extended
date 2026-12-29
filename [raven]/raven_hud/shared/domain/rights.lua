HudRights = {}

--@ Who may work what in a vehicle. The panel asks to dim its buttons, the server asks before anything happens

local Rights = HudRights

--@ The numbers the client sends
Rights.ACTION = { door = 1, window = 2, hood = 3, trunk = 4, seat = 5, engine = 6, hazard = 7 }

--@ The option of features.panel for each action
Rights.FEATURE = { "doors", "windows", "hood", "trunk", "seats", "engine", "hazard" }

--@ The highest number behind the action. Seats start at -1
local MOST <const> = { 3, 3, 0, 0, 15, 0, 0 }

local ACTION <const> = Rights.ACTION

--@ 0 is the left side, where the driver sits
local function sideOf(seat)
    return (seat + 1) % 2
end

local function ownDoor(seat)
    return seat <= 2 and seat + 1 or 2 + sideOf(seat)
end

---@param action any
---@param index any
---@return boolean
function Rights.known(action, index)
    local most = math.type(action) == "integer" and MOST[action]
    return most ~= nil and most ~= false and math.type(index) == "integer" and index >= (action == ACTION.seat and -1 or 0) and index <= most
end

---@param action integer
---@param index integer Door, window or seat, 0 for the rest
---@param who table { seat = nil outside, speed, cuffed, down, taken = the wanted seat }
---@param rules table { reach = "side" or "door", seatSpeed, standing }
---@return boolean allowed
---@return string|nil why
function Rights.may(action, index, who, rules)
    if not Rights.known(action, index) then
        return false, "wrong"
    elseif not who.seat then
        return false, "no_vehicle"
    elseif who.down then
        return false, "down"
    elseif who.cuffed then
        return false, "cuffed"
    end
    local driver = who.seat == -1
    if action == ACTION.seat then
        if index == who.seat then
            return false, "same"
        elseif who.taken then
            return false, "taken"
        elseif (driver or index == -1) and who.speed > rules.standing then
            return false, "moving"
        elseif who.speed > rules.seatSpeed then
            return false, "speed"
        end
        return true
    elseif driver then
        return true
    elseif action ~= ACTION.door and action ~= ACTION.window then
        return false, "driver"
    elseif rules.reach == "door" and index ~= ownDoor(who.seat) or index % 2 ~= sideOf(who.seat) then
        return false, "side"
    end
    return true
end

return Rights
