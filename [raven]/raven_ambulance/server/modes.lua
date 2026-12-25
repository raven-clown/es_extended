MedicModes = {}

--@ Which player is in an event, and what that event wants on their screen. The resource that set a mode owns it: when it stops, the mode
--@ is gone

local Modes, Mode = MedicModes, MedicMode

--@ { [playerId] = { mode, used, askAgain, owner, stamp } } askAgain is when the team can be asked again, stamp changes with the buttons
local modes = {}
local stamps = 0

---@return table|nil { mode, used, owner, stamp }
function Modes.of(playerId)
    return modes[playerId]
end

--@ Whether a press on the screen before still means the same
local function sameButtons(a, b)
    if #a.actions ~= #b.actions then
        return false
    end
    for i, action in ipairs(a.actions) do
        local other = b.actions[i]
        if action.id ~= other.id or action.kind ~= other.kind or action.fee ~= other.fee then
            return false
        end
    end
    return true
end

---@param raw table see README
---@param owner string the resource
---@return boolean ok, string|nil why
function Modes.set(playerId, raw, owner)
    local mode, why = Mode.read(raw)
    if not mode then
        return false, why
    end
    local before = modes[playerId]
    if before and before.owner ~= owner then
        return false, ("the player is in a mode of %s"):format(before.owner)
    end
    --@ The same event again only changes the screen, whoever is out of lives stays out
    local same = before and before.mode.name == mode.name
    mode.till = mode.ends and os.time() + mode.ends or nil
    if same and sameButtons(before.mode, mode) then
        before.mode = mode
        return true
    end
    stamps = stamps + 1
    modes[playerId] = { mode = mode, used = same and before.used or 0, askAgain = same and before.askAgain or nil, owner = owner, stamp = stamps }
    return true
end

---@param owner string|nil nil clears it whoever set it
---@return boolean cleared
function Modes.clear(playerId, owner)
    local entry = modes[playerId]
    if not entry or owner and entry.owner ~= owner then
        return false
    end
    modes[playerId] = nil
    return true
end

---@return integer[] playerIds
function Modes.ofOwner(owner)
    local out = {}
    for playerId, entry in pairs(modes) do
        if entry.owner == owner then
            out[#out + 1] = playerId
        end
    end
    return out
end

function Modes.leave(playerId)
    modes[playerId] = nil
end

return Modes
