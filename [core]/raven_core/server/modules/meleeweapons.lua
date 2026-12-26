local melee <const> = (Config.AntiCheat or {}).Melee or {}
local names <const> = {}

--@ [hash] = hash of the entry in Melee.Weapons it belongs to
Core.MeleeWeapons = {}

for _, entry in ipairs(melee.Weapons or { "WEAPON_UNARMED" }) do
    local hash <const> = type(entry) == "string" and joaat(entry) or math.type(entry) == "integer" and entry

    if hash then
        Core.MeleeWeapons[hash & 0xFFFFFFFF] = hash & 0xFFFFFFFF

        if type(entry) == "string" then
            names[#names + 1] = entry:upper()
        end
    else
        Console.warning("anticheat", "Melee.Weapons takes weapon names, %s does not fit", tostring(entry))
    end
end

if melee.Variants == false then
    return
end

--@ The longest name first, a variant in the list has variants of its own
table.sort(names, function(a, b)
    return #a > #b
end)

for _, weapon in ipairs(Config.Weapons or {}) do
    local name <const> = type(weapon.name) == "string" and weapon.name:upper()
    local hash <const> = name and joaat(name) & 0xFFFFFFFF

    if hash and not Core.MeleeWeapons[hash] then
        for i = 1, #names do
            if name:sub(1, #names[i] + 1) == names[i] .. "_" then
                Core.MeleeWeapons[hash] = joaat(names[i]) & 0xFFFFFFFF
                break
            end
        end
    end
end
