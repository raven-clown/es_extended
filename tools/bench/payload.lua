local floor = math.floor

local function strSize(n)
    if n < 32 then return 1 + n end
    if n < 256 then return 2 + n end
    if n < 65536 then return 3 + n end
    return 5 + n
end

local function intSize(v)
    if v >= 0 then
        if v < 128 then return 1 end
        if v < 256 then return 2 end
        if v < 65536 then return 3 end
        if v < 4294967296 then return 5 end
        return 9
    end
    if v >= -32 then return 1 end
    if v >= -128 then return 2 end
    if v >= -32768 then return 3 end
    if v >= -2147483648 then return 5 end
    return 9
end

local function header(n)
    if n < 16 then return 1 end
    if n < 65536 then return 3 end
    return 5
end

local function size(v)
    local t = type(v)
    if t == "nil" or t == "boolean" then return 1 end
    if t == "string" then return strSize(#v) end
    if t == "number" then
        if math.type(v) == "integer" then return intSize(v) end
        return 9
    end
    if t ~= "table" then return 1 end
    local n, total, array = 0, 0, true
    for k, value in pairs(v) do
        n = n + 1
        if array and k ~= n then array = false end
        total = total + size(value) + (array and 0 or size(k))
    end
    if not array then
        total = 0
        for k, value in pairs(v) do
            total = total + size(k) + size(value)
        end
    end
    return header(n) + total
end

local function args(...)
    local total = 0
    for i = 1, select("#", ...) do
        total = total + size((select(i, ...)))
    end
    return total
end

local function clock(fn, rounds)
    local start = os.clock()
    for _ = 1, rounds do
        fn()
    end
    return (os.clock() - start) * 1000000 / rounds
end

local function kb(n)
    return ("%.2f KB"):format(n / 1024)
end

local function pct(before, after)
    return ("%d%%"):format(floor((1 - after / before) * 100 + 0.5))
end

local THAI = { "ขนมปัง", "น้ำดื่ม", "ผ้าพันแผล", "ชุดปฐมพยาบาล", "แร่เหล็ก", "ไม้ซุง", "ปลาทูน่า", "กุญแจรถ" }
local catalog = {}
local names = {}
for i = 1, 600 do
    local name = ("item_%03d_%s"):format(i, i % 3 == 0 and "material" or "food")
    names[i] = name
    catalog[name] = {
        name = name,
        label = i % 2 == 0 and (THAI[i % #THAI + 1] .. " " .. i) or ("Item label " .. i),
        weight = i % 5 == 0 and 0.25 or i % 7,
        limit = -1,
    }
end

local function fullInventory(n)
    local inv = {}
    for i = 1, n do
        local def = catalog[names[i]]
        inv[names[i]] = { name = def.name, count = i * 3, label = def.label, weight = def.weight, limit = def.limit }
    end
    return inv
end

local function load_cfx(rel)
    local lines = {}
    for line in (__read(rel) .. "\n"):gmatch("(.-)\r?\n") do
        lines[#lines + 1] = line:gsub("^(%s*)([%w_%.]+)%s*([%+%-])=%s*(.-)%s*$", "%1%2 = %2 %3 (%4)")
    end
    return assert(load(table.concat(lines, "\n"), "@" .. rel))()
end

local getInventory = load_cfx("raven_core/server/classes/player/functions/getInventory.lua")

ESX = { Items = catalog, GetConfig = function() return { { name = "money", label = "Cash" }, { name = "black_money", label = "Dirty money" } } end, DiscordLog = function() end }
Core = {}
pcall(load_module, "raven_core/shared/modules/catalog.lua")

print("")
print("== login inventory payload (msgpack bytes, inventory field only) ==")
for _, n in ipairs({ 50, 100, 200 }) do
    local self = { inventory = fullInventory(n) }
    local before = size(getInventory(self))
    local after = size(getInventory(self, true))
    local expand = ESX.ExpandInventory and clock(function()
        ESX.ExpandInventory(getInventory(self, true), catalog)
    end, 2000)
    print(("%3d items  before %s  after %s  smaller %s%s"):format(n, kb(before), kb(after), pct(before, after),
        expand and ("  client expand %.1f us"):format(expand) or ""))
end

print("")
print("== item catalog replication ==")
local compact = ESX.CompactCatalog and ESX.CompactCatalog(catalog) or catalog
print(("GlobalState.Items, 600 items, every join: %s"):format(kb(size(catalog))))
if ESX.CatalogVersion then
    local version = ESX.CatalogVersion(compact)
    print(("after, cached: version only %d bytes; cache miss: latent %s"):format(size(version), kb(size(compact))))
    print(("version hash of 600 items %.0f us"):format(clock(function() ESX.CatalogVersion(compact) end, 200)))
end

print("")
print("== job state bag (bytes per set) ==")
local job = { id = 7, name = "police", label = "ตำรวจ", grade = 3, grade_name = "sergeant", grade_label = "จ่าสิบตำรวจ", grade_salary = 4500, onDuty = true }
print(("full job %d bytes, name and grade %d bytes"):format(size(job) + 11, size({ name = job.name, grade = job.grade }) + 11))

print("")
print("== vault move, 200 item kinds, one viewer ==")
json = { encode = function() return "{}" end, decode = function() return {} end }
function GetGameTimer() return 1 end
function GetCurrentResourceName() return "raven_vault" end
function GetInvokingResource() return "raven_vault" end
function CreateThread() end
function AddEventHandler() end
function Wait() end
MySQL = { ready = function() end, query = { await = function() return {} end }, single = { await = function() return nil end }, update = { await = function() return 1 end } }
exports = { raven_core = { getSharedObject = function() return ESX end, ledgerHolder = function() end, ledgerContext = function() end, itemAllowed = function() return true end } }
ESX.GetWeaponLabel = function(name) return name end

local sent = 0
function TriggerClientEvent(_, _, ...)
    sent = args(...)
end

load_module("raven_lib/shared/domain/storage.lua")
load_module("raven_lib/adapters/storage.lua")
load_module("raven_lib/storage.lua")
local store = RavenStorage.new({ table = "raven_vault", key = "id", event = "raven_vault:update" })
local items = {}
for i = 1, 200 do
    items[names[i]] = i * 4
end
store.cache.V = { items = items, accounts = { money = 50000 }, weapons = { WEAPON_PISTOL = { { ammo = 10 } } }, touched = 1 }
store:watch("V", 1)

local openPayload = store.compact and store:compact("V") or store:snapshot("V")
local openBefore = size(store:snapshot("V"))
print(("open payload  before %s  after %s"):format(kb(openBefore), kb(size(openPayload))))

local xPlayer = {
    getInventoryItem = function() return { count = 1000 } end,
    canCarryItem = function() return true end,
    addInventoryItem = function() return true end,
    removeInventoryItem = function() end,
}
local rules = RavenStorage.rules({})
rules.capacity, rules.mode = 10000000, "weight"
local flip = true
local function oneMove()
    flip = not flip
    assert(store:move(xPlayer, "V", flip and "put" or "take", "items", names[10], 1, rules), "move failed")
    store:broadcast("V", store:capacityText("V", rules))
end
oneMove()
print(("per move sent %s"):format(kb(sent)))
print(("per move server Lua (move + broadcast) %.1f us"):format(clock(oneMove, 2000)))
print("")
