BattleBook = {}

--@ The config as it counts, and what every other file on the server needs

local Book = BattleBook

local function say(text, ...)
    Console.warning("config", text, ...)
end

Book.features = BattleFeatures.read(Config.Features, say)
Book.settings = BattleSettings.read(Config, Book.features, joaat, say)
--@ True once the tables were read. No room before that
Book.ready = false

local settings <const> = Book.settings

--@ The code of a weapon as text for the database, its hash when the config does not know it. 0 are fists
---@return string
function Book.weaponName(code)
    return code == 0 and "WEAPON_UNARMED" or settings.weapons.name(code) or tostring(code)
end

---@return string
function Book.arena(place)
    return settings.arenas[place].name
end

---@return integer 20261225
function Book.day(at)
    return math.tointeger(tonumber(os.date("%Y%m%d", at)))
end

---@return integer the second the day began
function Book.morning(at)
    local now = os.date("*t", at)
    return os.time({ year = now.year, month = now.month, day = now.day, hour = 0, min = 0, sec = 0 })
end

return Book
