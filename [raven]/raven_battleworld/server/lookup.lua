BattleLookup = {}

--@ Answers of the database that are used again for a while, and how people, gangs, weapons and arenas travel to the page

local Lookup, Book, Records, Wire = BattleLookup, BattleBook, BattleRecords, BattleWire

local settings <const> = Book.settings
local KEEP <const> = settings.memory.ranking.keep * 1000
--@ Answers that are remembered before old ones are thrown away
local MOST <const> = 300

--@ { [key] = { till, value } or { waiting } }
local kept, size = {}, 0
--@ Everybody the page was told about has a number, their identifier stays here
local people, numbers = {}, {}

local function sweep(now)
    size = 0
    for key, entry in pairs(kept) do
        if entry.till and now >= entry.till then
            kept[key] = nil
        else
            size = size + 1
        end
    end
end

--@ Asks once, however many want to know it at the same time. What fails is not remembered
---@param run fun(): any
---@return boolean ok, any value
function Lookup.keep(key, run)
    local now, entry = GetGameTimer(), kept[key]
    if entry and entry.waiting then
        local answer = Citizen.Await(entry.waiting)
        return answer.ok, answer.value
    elseif entry and now < entry.till then
        return true, entry.value
    end
    if size >= MOST then
        sweep(now)
    end
    size = size + (entry and 0 or 1)
    entry = { waiting = promise.new() }
    kept[key] = entry
    local ok, value = Records.try(("%s could not be read"):format(key), run)
    if kept[key] == entry then
        kept[key] = ok and { till = GetGameTimer() + KEEP, value = value } or nil
    end
    entry.waiting:resolve({ ok = ok, value = value })
    return ok, value
end

--@ A result was put right, everything is asked again
function Lookup.forget()
    kept, size = {}, 0
end

---@param identifier string
---@return integer
function Lookup.number(identifier)
    if not numbers[identifier] then
        people[#people + 1] = identifier
        numbers[identifier] = #people
    end
    return numbers[identifier]
end

---@return string|nil identifier
function Lookup.who(number)
    return people[number]
end

--@ The gang of somebody, 0 without one
---@return integer
function Lookup.gang(identifier)
    local _, id = Lookup.keep("gang of " .. identifier, function()
        return Config.Gang.holds(identifier) or 0
    end)
    return id or 0
end

---@return table<integer, table> gangs by their id
function Lookup.gangs()
    local ok, gangs = Lookup.keep("gangs", function()
        local out = {}
        for _, gang in ipairs(Config.Gang.all()) do
            out[gang.id] = gang
        end
        return out
    end)
    return ok and gangs or {}
end

--@ One side of a match that is over. A gang that does not exist any more keeps the name it had
---@param place integer 1 or 2
function Lookup.side(id, name, place)
    local colors = type(Config.Colors) == "table" and Config.Colors or {}
    return Wire.side.pack(Lookup.gangs()[id] or { id = id, name = name, tag = "", color = colors[place] })
end

--@ Every gang the rows name, once
---@param ids table<integer, boolean>
---@param names table<integer, string>|nil what they were called when they still existed
function Lookup.sides(ids, names)
    local out, gangs = {}, Lookup.gangs()
    for id in pairs(ids) do
        if id > 0 and (gangs[id] or names and names[id]) then
            out[#out + 1] = Wire.side.pack(gangs[id] or { id = id, name = names[id], tag = "" })
        end
    end
    return out
end

local places = {}
for i, weapon in ipairs(settings.weapons.list) do
    places[weapon.name] = i
end
local arenas = {}
for i, arena in ipairs(settings.arenas) do
    arenas[arena.name] = i
end

--@ Its place in the config, or the name when the config does not have it any more. 0 are fists
function Lookup.weapon(name)
    return name == "WEAPON_UNARMED" and 0 or places[name] or name
end

--@ The name of a weapon the page asks for
---@return string|nil
function Lookup.weaponName(value)
    if value == 0 then
        return "WEAPON_UNARMED"
    elseif type(value) == "string" then
        return value
    end
    local weapon = settings.weapons.list[math.tointeger(value) or 0]
    return weapon and weapon.name or nil
end

function Lookup.arena(name)
    return arenas[name] or name
end

return Lookup
