MedicModes = {}

--@ Which player is in an event, and what that event wants on their screen. The resource that set a mode owns it: when it stops, the mode
--@ is gone

local Modes, Mode = MedicModes, MedicMode

--@ { [playerId] = { mode, used, owner, stamp } }
local modes = {}
local stamps = 0

---@return table|nil { mode, used, owner, stamp }
function Modes.of(playerId)
    return modes[playerId]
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
    stamps = stamps + 1
    modes[playerId] = { mode = mode, used = same and before.used or 0, owner = owner, stamp = stamps }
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
