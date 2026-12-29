HudPanel = {}

--@ The car panel. It dims what this player may not work, the server checks each press again

local Panel, Page, View, Car = HudPanel, HudPage, HudView, HudCar
local feature <const>, set <const> = Page.features.panel, Page.set
local yes <const>, Rights <const>, Values <const> = Page.yes, HudRights, HudValues
local ACTION <const> = Rights.ACTION
local NAMES <const> = { "door", "window", "hood", "trunk", "seat", "engine", "hazard" }

--@ Looking around, aiming, shooting and the weapon wheel, and the menu that Esc would open. Driving stays
local BLOCKED <const> = { 1, 2, 24, 25, 37, 68, 69, 70, 91, 92, 99, 100, 106, 114, 140, 141, 142, 199, 200, 257, 263, 330, 331 }
--@ ms the menu of the game stays shut after Esc closed the panel
local AFTER <const> = 300
--@ ms between two presses, never faster than the server takes them
local PAUSE <const> = math.max(set.panel.pause, set.rate.refill)

local open, pressed = false, -100000

local function who(car, action, index)
    return {
        seat = car.seat, speed = Values.speed(GetEntitySpeed(car.vehicle), set.units), down = View.down(),
        cuffed = RavenHooks.blocks("IsCuffed"),
        taken = action == ACTION.seat and not yes(IsVehicleSeatFree(car.vehicle, index)),
    }
end

---@return boolean allowed
---@return string|nil why
local function may(car, action, index)
    if not feature or not feature[Rights.FEATURE[action]] then
        return false, "off"
    end
    return Rights.may(action, index, who(car, action, index), set.panel)
end

local function look(car)
    local vehicle = car.vehicle
    local model = GetEntityModel(vehicle)
    local there, usable = {}, {}
    for door = 0, 5 do
        there[door + 1] = yes(GetIsDoorValid(vehicle, door))
    end
    for index = 0, 3 do
        usable[index + 1] = Rights.may(ACTION.door, index, { seat = car.seat, speed = 0 }, set.panel)
    end
    local seats = {}
    for seat = -1, math.min(15, GetVehicleModelNumberOfSeats(model) - 2) do
        seats[#seats + 1] = seat == car.seat and 2 or yes(IsVehicleSeatFree(vehicle, seat)) and 0 or 1
    end
    local name = GetLabelText(GetDisplayNameFromVehicleModel(model))
    local state = Entity(vehicle).state
    Page.put("panel", {
        plate = (GetVehicleNumberPlateText(vehicle) or ""):match("^%s*(.-)%s*$"),
        name = name ~= "NULL" and name or GetDisplayNameFromVehicleModel(model),
        there = Values.mask(there), usable = Values.mask(usable), driver = car.seat == -1, seats = seats,
        windows = tonumber(state.hudWindows) or 0, hazard = state.hudHazard == true,
        engine = yes(GetIsVehicleEngineRunning(vehicle)), lock = Car.locked(car), doors = Car.doors(car), tyres = Car.tyres(car),
    })
end

function Panel.close()
    if not open then
        return
    end
    open = false
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    Page.put("view", { panel = false })
    Page.flush()
end

--@ The game asks for this with every frame, and only while the panel is open
local function guard(mine)
    local till = GetGameTimer() + AFTER
    while open == mine or GetGameTimer() < till do
        till = open == mine and GetGameTimer() + AFTER or till
        for _, control in ipairs(BLOCKED) do
            DisableControlAction(0, control, true)
        end
        DisablePlayerFiring(PlayerId(), true)
        Wait(0)
    end
end

local function watch(mine)
    while open == mine do
        local car = Car.now()
        if not car or car.kind ~= "car" or not View.shown() or View.down() or RavenHooks.blocks("IsCuffed") then
            return Panel.close()
        end
        look(car)
        Page.flush()
        Wait(set.update.panel)
    end
end

---@return boolean opened
---@return string|nil why
function Panel.open()
    local car = Car.now()
    if open then
        return true
    elseif not feature then
        return false, "off"
    elseif not car or car.kind ~= "car" then
        return false, "no_vehicle"
    elseif View.down() then
        return false, "down"
    elseif RavenHooks.blocks("IsCuffed") then
        return false, "cuffed"
    elseif not View.shown() or not Page.isReady() then
        return false
    end
    local mine = {}
    open = mine
    look(car)
    Page.put("view", { panel = true })
    Page.flush()
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)
    CreateThread(function()
        guard(mine)
    end)
    CreateThread(function()
        watch(mine)
    end)
    return true
end

---@return boolean sent
---@return string|nil why
function Panel.use(action, index)
    local car, now = Car.now(), GetGameTimer()
    if not car then
        return false, "no_vehicle"
    elseif now - pressed < PAUSE then
        return false
    end
    local ok, why = may(car, action, index)
    if ok then
        ok, why = RavenHooks.allow("WillUse", NAMES[action], index, car.vehicle)
    end
    if not ok then
        return false, why
    end
    pressed = now
    TriggerServerEvent("raven_hud:use", action, index)
    return true
end

RegisterNUICallback("use", function(data, cb)
    cb(1)
    if open and type(data) == "table" and Rights.known(data.action, data.index) then
        local ok, why = Panel.use(data.action, data.index)
        if not ok then
            Page.tell(why)
        end
    end
end)

RegisterNUICallback("close", function(_, cb)
    cb(1)
    Panel.close()
end)

if feature then
    local entry = set.keys.panel
    if entry then
        RegisterCommand(entry.command, function()
            if open then
                Panel.close()
            elseif not yes(IsPauseMenuActive()) and not yes(IsNuiFocused()) then
                local _, why = Panel.open()
                --@ On foot the key belongs to other scripts
                if why ~= "no_vehicle" or Car.now() then
                    Page.tell(why)
                end
            end
        end, false)
        RegisterKeyMapping(entry.command, Config.Locale.key_panel, "keyboard", entry.key or "")
    end
end

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and open then
        SetNuiFocus(false, false)
        SetNuiFocusKeepInput(false)
    end
end)

---@return boolean opened
exports("openPanel", function()
    return (Panel.open())
end)

exports("closePanel", Panel.close)

---@return boolean
exports("isPanelOpen", function()
    return open ~= false
end)

--@ The same as a press in the panel, with all of its rules. It does not have to be open
---@param action string "door", "window", "hood", "trunk", "seat", "engine" or "hazard"
---@param index integer|nil The door or window from 0, the seat from -1
---@return boolean sent
---@return string|nil why A key of config.locale.lua
exports("use", function(action, index)
    index = math.tointeger(tonumber(index) or 0)
    if not Rights.known(ACTION[action], index) then
        return false, "wrong"
    end
    return Panel.use(ACTION[action], index)
end)
