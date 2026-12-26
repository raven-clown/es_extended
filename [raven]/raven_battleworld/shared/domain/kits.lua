BattleKits = {}

--@ Kits a room hands out, and what has to happen to the weapons of somebody who gets one. What they had before is written into a note that is
--@ saved together with their weapons: { kit, own = { weapon, ... } as they were, lent = { name, ... } they did not have }.
--@ A weapon is { name, ammo, tint, components }

local Kits, Read = BattleKits, BattleRead

local function weaponOf(raw)
    local components = {}
    for i, component in ipairs(type(raw.components) == "table" and raw.components or {}) do
        components[i] = tostring(component)
    end
    return { name = raw.name, ammo = math.max(0, math.tointeger(tonumber(raw.ammo)) or 0), tint = math.max(0, math.tointeger(tonumber(raw.tint)) or 0), components = components }
end

---@param weapons table from BattleWeapons.read
---@return table[] { { name, weapons, codes = { [code] = true }, list = { code, ... }, armour = number or false } }
function Kits.read(raw, weapons, hashOf, say)
    local out, names = {}, {}
    for i, entry in ipairs(Read.table(say, "Config.Kits", raw)) do
        entry = type(entry) == "table" and entry or {}
        local kit = { name = entry.name, weapons = {}, codes = {}, list = {} }
        for _, weapon in ipairs(type(entry.weapons) == "table" and entry.weapons or {}) do
            weapon = type(weapon) == "table" and weapon or { name = weapon }
            local code = type(weapon.name) == "string" and weapons.code(hashOf(weapon.name)) or 0
            if not weapons.known(code) then
                say("the kit %s has the weapon %s, which is not in Config.Weapons", tostring(entry.name or i), tostring(weapon.name))
            elseif not kit.codes[code] then
                kit.weapons[#kit.weapons + 1], kit.list[#kit.list + 1], kit.codes[code] = weaponOf(weapon), code, true
            end
        end
        if type(kit.name) ~= "string" or names[kit.name] or #kit.weapons == 0 then
            say("the kit %d needs a name of its own and at least one weapon", i)
        else
            kit.armour = entry.armour ~= nil and Read.number(say, ("armour of the kit %s"):format(kit.name), entry.armour, 0, 0, 100) or false
            names[kit.name] = true
            out[#out + 1] = kit
        end
    end
    return out
end

--@ The note as it comes out of the row of a player
---@return table|nil
function Kits.note(raw)
    if type(raw) ~= "table" or type(raw.own) ~= "table" or type(raw.lent) ~= "table" then
        return nil
    end
    local out = { kit = tostring(raw.kit), own = {}, lent = {} }
    for _, weapon in ipairs(raw.own) do
        if type(weapon) == "table" and type(weapon.name) == "string" then
            out.own[#out.own + 1] = weaponOf(weapon)
        end
    end
    for _, name in ipairs(raw.lent) do
        out.lent[#out.lent + 1] = tostring(name)
    end
    return out
end

local function byName(list)
    local out = {}
    for _, weapon in ipairs(list) do
        out[weapon.name] = weapon
    end
    return out
end

--@ Whether something of the kit is missing or used up
---@param arms table[] what they have
---@return boolean
function Kits.wants(kit, arms)
    local has = byName(arms)
    for _, weapon in ipairs(kit.weapons) do
        if not has[weapon.name] or (has[weapon.name].ammo or 0) < weapon.ammo then
            return true
        end
    end
    return false
end

--@ Hands the kit out, or fills it up
---@param arms table[] what they have now
---@param note table|nil from the last time
---@param used fun(name: string): boolean whether a weapon is gone once it is used up, like something to throw
---@param keep boolean|string|nil an own weapon that is gone comes back in the end as well, true for all of them or the name of one
---@return table note, table change { give = names, set = weapons }, string[] gone own weapons that went somewhere else
function Kits.fill(kit, arms, note, used, keep)
    local has, change, gone = byName(arms), { give = {}, set = {} }, {}
    local own, lent = {}, {}
    if note then
        for _, weapon in ipairs(note.own) do
            own[weapon.name] = weapon
        end
        for _, name in ipairs(note.lent) do
            lent[name] = true
        end
    end
    local out = { kit = kit.name, own = {}, lent = {} }
    for _, weapon in ipairs(kit.weapons) do
        local name = weapon.name
        if not own[name] and not lent[name] then
            own[name], lent[name] = has[name] and weaponOf(has[name]) or nil, not has[name] or nil
        elseif own[name] and not has[name] and keep ~= true and keep ~= name and not used(name) then
            own[name], lent[name] = nil, true
            gone[#gone + 1] = name
        end
        if own[name] then
            out.own[#out.own + 1] = own[name]
        else
            out.lent[#out.lent + 1] = name
        end
        if not has[name] then
            change.give[#change.give + 1] = name
        end
        change.set[#change.set + 1] = weapon
    end
    return out, change, gone
end

--@ What was only lent goes at once, the rest when their game does not count bullets any more
---@return table note, table change, string[] gone
function Kits.release(arms, note, used)
    local change, gone = Kits.back(arms, { own = {}, lent = note.lent }, used)
    return { kit = note.kit, own = note.own, lent = {} }, change, gone
end

--@ What was lent and is still there
---@return string[]
function Kits.still(arms, note)
    local has, out = byName(arms), {}
    for _, name in ipairs(note.lent) do
        if has[name] then
            out[#out + 1] = name
        end
    end
    return out
end

---@return boolean own, boolean lent
function Kits.holds(note, name)
    local own, lent = false, false
    for _, weapon in ipairs(note.own) do
        own = own or weapon.name == name
    end
    for _, one in ipairs(note.lent) do
        lent = lent or one == name
    end
    return own, lent
end

--@ Takes the kit away again. What they had is as it was
---@return table change { take = names, give = names, set = weapons }, string[] gone weapons nobody has any more
function Kits.back(arms, note, used)
    local has, change, gone = byName(arms), { take = {}, give = {}, set = {} }, {}
    for _, name in ipairs(note.lent) do
        if has[name] then
            change.take[#change.take + 1] = name
        elseif not used(name) then
            gone[#gone + 1] = name
        end
    end
    for _, weapon in ipairs(note.own) do
        if has[weapon.name] or used(weapon.name) then
            if not has[weapon.name] then
                change.give[#change.give + 1] = weapon.name
            end
            change.set[#change.set + 1] = weapon
        else
            gone[#gone + 1] = weapon.name
        end
    end
    return change, gone
end

return Kits
