HudStrap = {}

--@ The seat belt of this player. Who flies out of the windscreen the game decides, it only gets told from which hit on

local Strap, Page, View = HudStrap, HudPage, HudView
local feature <const>, set <const> = Page.features.belt, Page.set
local yes <const> = Page.yes

--@ The ped leaves through the windscreen in a hard crash
local THROWN <const> = 32
--@ Getting out of a vehicle
local EXIT <const> = 75
local METRES <const> = set.units == "mph" and 2.236936 or 3.6
--@ ms between two messages to the server, slower than its limit
local PAUSE <const> = set.rate.refill + 100

local belt <const> = HudBelt.new(set.belt)
belt.leave()
local thrown, told, telling, holding = nil, false, false, nil

local function throws(ped, on)
    if not feature or not feature.throw or thrown == on then
        return
    end
    thrown = on
    if on then
        local speed = set.belt.throwSpeed / METRES
        SetFlyThroughWindscreenParams(speed, speed, 17.0, set.belt.throwForce + 0.0)
    end
    SetPedConfigFlag(ped, THROWN, on)
end

--@ The game does it its own way again
local function usual(ped)
    if thrown ~= nil then
        thrown = nil
        ResetFlyThroughWindscreenParams()
        SetPedConfigFlag(ped, THROWN, true)
    end
end

--@ The server only keeps it for its export. It hears about the first change at once, and after quick presses only how it ended
local function tell()
    if telling or told == belt.on() then
        return
    end
    telling = true
    CreateThread(function()
        while told ~= belt.on() do
            told = belt.on()
            TriggerServerEvent("raven_hud:belt", told)
            Wait(PAUSE)
        end
        telling = false
    end)
end

local function changed(on)
    tell()
    RavenHooks.run("Belted", on)
end

--@ While it is closed the key to get out does nothing
local function hold(mine)
    while holding == mine and belt.on() do
        DisableControlAction(0, EXIT, true)
        if yes(IsDisabledControlJustPressed(0, EXIT)) then
            Page.tell("unbuckle", "info")
        end
        Wait(0)
    end
end

--@ Into a vehicle, or onto another seat of it
---@param has boolean It has belts
function Strap.enter(ped, has)
    local was = belt.leave()
    belt.enter(feature ~= false and has)
    if has then
        throws(ped, true)
    end
    if was then
        changed(false)
    end
end

function Strap.leave(ped)
    local was = belt.leave()
    usual(ped)
    if was then
        changed(false)
    end
end

---@return integer mark HudBelt.MARK
function Strap.look(speed)
    if not feature then
        return HudBelt.MARK.none
    end
    if feature.warning and belt.warn(GetGameTimer(), speed) and (not Page.features.sounds or Page.features.sounds.warning) then
        Page.sound("warning")
    end
    return belt.mark(speed)
end

---@param on boolean|nil nil changes it
---@return boolean done
---@return string|nil why
function Strap.set(on)
    if not feature then
        return false, "off"
    elseif not belt.fitted() then
        return false, "no_belt"
    elseif View.down() then
        return false, "down"
    elseif RavenHooks.blocks("IsCuffed") then
        return false, "cuffed"
    end
    if on == nil then
        on = not belt.on()
    end
    if not belt.set(on) then
        return true
    end
    throws(PlayerPedId(), not on)
    if Page.features.sounds and Page.features.sounds.belt then
        Page.sound(on and "buckle" or "unbuckle")
    end
    changed(on)
    if on and feature.keep then
        local mine = {}
        holding = mine
        CreateThread(function()
            hold(mine)
        end)
    end
    return true
end

if feature then
    local entry = set.keys.belt
    if entry then
        RegisterCommand(entry.command, function()
            if not yes(IsPauseMenuActive()) then
                local _, why = Strap.set(nil)
                --@ On foot the key belongs to other scripts
                if why ~= "no_belt" or yes(IsPedInAnyVehicle(PlayerPedId(), false)) then
                    Page.tell(why)
                end
            end
        end, false)
        RegisterKeyMapping(entry.command, Config.Locale.key_belt, "keyboard", entry.key or "")
    end
    AddEventHandler("onResourceStop", function(name)
        if name == GetCurrentResourceName() then
            usual(PlayerPedId())
        end
    end)
end

---@return boolean
exports("isBelted", belt.on)

---@param on boolean
---@return boolean done false on foot, without belts, cuffed or down
exports("setBelt", function(on)
    return (Strap.set(on == true))
end)
