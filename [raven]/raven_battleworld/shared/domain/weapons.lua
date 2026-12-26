BattleWeapons = {}

--@ The weapons of Config.Weapons. A weapon travels and counts as its place in the list, one that is not in it as its hash

local Weapons, Read = BattleWeapons, BattleRead

Weapons.KIND = { melee = 1, gun = 2 }
--@ More than any place in the list and less than any hash of a weapon
local PLACES <const> = 1000

local function unsigned(hash)
    hash = math.tointeger(tonumber(hash))
    return hash and hash & 0xFFFFFFFF or nil
end

Weapons.unsigned = unsigned

---@param raw table Config.Weapons
---@param hashOf fun(name: string): integer
---@param merge boolean the weapons in also are the same as their main one
---@return table { list = { { name, kind, most, also } }, code = fun(hash), main = fun(code), name = fun(code) }
function Weapons.read(raw, hashOf, merge, say)
    local list, byHash, mains, names = {}, {}, {}, {}
    local places = 0
    local function add(name, kind, most, main)
        local hash = unsigned(hashOf(name))
        if byHash[hash] then
            say("the weapon %s is in Config.Weapons twice, the second one is left out", name)
            return nil
        end
        places = places + 1
        list[places] = { name = name, kind = kind, most = most, main = main or places, hash = hash, hidden = main ~= nil and merge or nil }
        byHash[hash], mains[places], names[places] = places, merge and main or places, name
        return places
    end
    local extra = {}
    for i, entry in ipairs(Read.table(say, "Config.Weapons", raw)) do
        entry = type(entry) == "table" and entry or { name = entry }
        if type(entry.name) ~= "string" or entry.name == "" then
            say("the weapon %d of Config.Weapons has no name", i)
        elseif places < PLACES - 200 then
            local kind = Read.word(say, ("the kind of %s"):format(entry.name), entry.kind, 1, { "melee", "gun" })
            local most = entry.most ~= nil and Read.whole(say, ("most of %s"):format(entry.name), entry.most, 30, 0, 30) or nil
            local place = add(entry.name, kind, most)
            for _, other in ipairs(place and type(entry.also) == "table" and entry.also or {}) do
                extra[#extra + 1] = { name = other, kind = kind, most = most, main = place }
            end
        end
    end
    --@ After the main ones, so their places are the places of the config
    for _, entry in ipairs(extra) do
        if type(entry.name) == "string" then
            add(entry.name, entry.kind, entry.most, entry.main)
        end
    end

    local self = { list = list, unarmed = unsigned(hashOf("WEAPON_UNARMED")) }

    ---@return integer|nil code nil without a weapon
    function self.code(hash)
        hash = unsigned(hash)
        if not hash or hash == 0 or hash == self.unarmed then
            return nil
        end
        return byHash[hash] or hash
    end

    --@ What the limits count it as
    function self.main(code)
        return mains[code] or code
    end

    ---@return string|nil name nil when it is not in the list
    function self.name(code)
        return names[code]
    end

    function self.kind(code)
        local entry = list[code]
        return entry and entry.kind or nil
    end

    function self.known(code)
        return list[code] ~= nil
    end

    return self
end

return Weapons
