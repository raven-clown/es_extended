BattleCopies = {}

--@ Copies of the people of a match that only this player sees, for the line of the winners and the best moment

local Copies, Screen = BattleCopies, BattleScreen

local weapons <const> = Screen.settings.weapons
--@ ms an animation has to load
local PATIENCE <const> = 1500

---@param match table from BattleHere.match
---@param place integer
---@return integer|nil ped nil when they are not on the server any more
function Copies.of(match, place, x, y, z, h)
    local person = match.people[place]
    local player = place == match.place and PlayerId() or person and GetPlayerFromServerId(person.id or -1) or -1
    local source = player ~= -1 and GetPlayerPed(player) or 0
    if source == 0 then
        return nil
    end
    local ped = ClonePed(source, false, false, true)
    Copies.still(ped, x, y, z, h)
    ClearPedBloodDamage(ped)
    return ped
end

--@ It stands where it is put and nothing happens to it
function Copies.still(ped, x, y, z, h)
    SetEntityCoordsNoOffset(ped, x, y, z, false, false, false)
    SetEntityHeading(ped, h)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
end

---@param clip table|nil { dict, clip }
---@return boolean
function Copies.load(clip)
    if type(clip) ~= "table" or type(clip.dict) ~= "string" or type(clip.clip) ~= "string" then
        return false
    end
    RequestAnimDict(clip.dict)
    local limit = GetGameTimer() + PATIENCE
    while not HasAnimDictLoaded(clip.dict) and GetGameTimer() < limit do
        Wait(20)
    end
    return HasAnimDictLoaded(clip.dict)
end

--@ Everything a copy can do, see Config.Play.anims
---@param loaded string[] gets the names to give back with RemoveAnimDict
---@return table { [name] = clip }
function Copies.clips(loaded)
    local raw, out = type(Config.Play) == "table" and Config.Play.anims or nil, {}
    for _, name in ipairs({ "idle", "walk", "run", "swing", "aim", "help", "down" }) do
        local clip = type(raw) == "table" and raw[name] or nil
        if Copies.load(clip) then
            out[name], loaded[#loaded + 1] = clip, clip.dict
        end
    end
    return out
end

function Copies.pose(ped, clip)
    if DoesEntityExist(ped) then
        TaskPlayAnim(ped, clip.dict, clip.clip, 4.0, -4.0, -1, 1, 0.0, false, false, false)
    end
end

--@ One of the poses of Config.Victory
---@param index integer who is next, they take turns
function Copies.cheer(ped, index)
    local list = type((Config.Victory or {}).anims) == "table" and Config.Victory.anims or {}
    local clip = #list > 0 and list[(index - 1) % #list + 1] or nil
    if Copies.load(clip) then
        Copies.pose(ped, clip)
        RemoveAnimDict(clip.dict)
    end
end

---@param code integer|nil as it travels, nil and 0 are fists
function Copies.arm(ped, code)
    local entry = weapons.list[code]
    local hash = entry and entry.hash or code and code ~= 0 and code or weapons.unarmed
    if hash ~= weapons.unarmed then
        GiveWeaponToPed(ped, hash, 1, false, true)
    end
    SetCurrentPedWeapon(ped, hash, true)
end

return Copies
