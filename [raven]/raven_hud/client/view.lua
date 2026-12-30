HudView = {}

--@ Whether anything is on the screen, which layout the dials have, and who has to make room for them

local View, Page, Radar = HudView, HudPage, HudRadar
local features <const>, set <const> = Page.features, Page.set
local yes <const> = Page.yes
local OWN <const>, KVP <const> = GetCurrentResourceName(), "raven_hud:mode"
local MODES <const> = { corner = true, middle = true }

local hiders <const> = HudHiders.new()
local mode, driving, shown = set.mode.default, false, false
local moved, down = {}, false

if set.mode.remember and not set.mode.lock then
    local saved = GetResourceKvpString(KVP)
    mode = MODES[saved] and saved or mode
end

---@return boolean
function View.shown()
    return shown
end

---@return boolean
function View.down()
    return down
end

local function makeRoom(map)
    if not features.notify then
        return
    end
    local after = HudPlaces.of({ shown = shown, mode = driving and features.dials and mode or nil, map = map }, set.notify)
    for position, at in pairs(HudPlaces.steps(moved, after)) do
        RavenHooks.run("MoveNotify", position, at and at[1] or nil, at and at[2] or nil)
    end
    moved = after
end

--@ Everything that follows from what changed
function View.refresh()
    local before = shown
    shown = Config.FrameworkLoaded() and not hiders.any()
    local map = Radar.wanted(shown, driving)
    Page.put("view", { shown = shown, mode = mode, car = driving, map = Radar.framed(map) })
    Page.flush()
    Radar.look(map)
    makeRoom(map)
    if before ~= shown then
        RavenHooks.run("Hidden", not shown)
    end
end

--@ With each look, what the game does by itself
function View.look()
    local hide = features.hide
    down = RavenHooks.blocks("IsDown")
    if hide then
        hiders.set(OWN, "pause", hide.pause and yes(IsPauseMenuActive()))
        hiders.set(OWN, "fade", hide.fade and (yes(IsScreenFadedOut()) or yes(IsPlayerSwitchInProgress())))
        hiders.set(OWN, "down", hide.down and down)
    end
    View.refresh()
end

---@param on boolean The player sits in a vehicle with dials
function View.drive(on)
    if driving ~= on then
        driving = on
        View.refresh()
    end
end

---@param on boolean
---@param reason string|nil
function View.hide(owner, on, reason)
    if hiders.set(owner, reason, on) then
        View.refresh()
    end
end

---@return boolean changed
---@return string|nil why
function View.setMode(value)
    if set.mode.lock then
        return false, "mode_locked"
    elseif not MODES[value] then
        return false, "mode_wrong"
    end
    if mode ~= value then
        mode = value
        if set.mode.remember then
            SetResourceKvp(KVP, value)
        end
        View.refresh()
    end
    return true
end

---@return string "corner" or "middle"
function View.mode()
    return mode
end

Page.onReady(View.refresh)

AddEventHandler("onClientResourceStop", function(name)
    if name ~= OWN and hiders.drop(name) then
        View.refresh()
    end
end)

--@ It forgot what we told it
AddEventHandler("onClientResourceStart", function(name)
    if name == "raven_notify" then
        moved = {}
    end
end)

if features.dials and not set.mode.lock then
    RegisterCommand(set.mode.command, function(_, args)
        local wanted = args[1] and args[1]:lower() or mode == "corner" and "middle" or "corner"
        local _, why = View.setMode(wanted)
        Page.tell(why)
    end, false)
    TriggerEvent("chat:addSuggestion", "/" .. set.mode.command, Config.Locale.command_mode, { { name = "corner | middle" } })
end

--@ Takes everything off the screen, also for several scripts at once: it comes back when all of them let go or stopped
---@param value boolean|nil false lets go
---@param reason string|nil For a script that has more than one reason at a time
exports("hide", function(value, reason)
    View.hide(GetInvokingResource() or OWN, value ~= false, type(reason) == "string" and reason or nil)
end)

---@return boolean
exports("isShown", View.shown)

---@return string mode "corner" or "middle"
exports("getMode", View.mode)

---@param value string "corner" or "middle"
---@return boolean done false when the config keeps everybody on one layout
exports("setMode", function(value)
    return (View.setMode(value))
end)
