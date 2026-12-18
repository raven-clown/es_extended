ESX = {}

joaat = function(name)
    local h = 0
    for i = 1, #name do
        h = (h * 31 + string.byte(name:lower(), i)) % 4294967296
    end
    return h
end

local inImage = {}
local notVehicle = {}
local classOf = {}

IsModelInCdimage = function(model) return inImage[model] == true end
IsModelAVehicle = function(model) return not notVehicle[model] end
GetVehicleClassFromName = function(model) return classOf[model] or 0 end

local overrides = {
    airtug = { "automobile", 11 },
    avisa = { "submarine", 14 },
    blimp = { "heli", 16 },
    blimp2 = { "heli", 16 },
    blimp3 = { "heli", 16 },
    caddy = { "automobile", 11 },
    caddy2 = { "automobile", 11 },
    caddy3 = { "automobile", 11 },
    chimera = { "automobile", 8 },
    docktug = { "automobile", 11 },
    forklift = { "automobile", 11 },
    kosatka = { "submarine", 14 },
    mower = { "automobile", 11 },
    policeb = { "bike", 18 },
    ripley = { "automobile", 11 },
    rrocket = { "automobile", 8 },
    sadler = { "automobile", 11 },
    sadler2 = { "automobile", 11 },
    scrap = { "automobile", 11 },
    slamtruck = { "automobile", 11 },
    stryder = { "automobile", 8 },
    submersible = { "submarine", 14 },
    submersible2 = { "submarine", 14 },
    thruster = { "heli", 19 },
    towtruck = { "automobile", 11 },
    towtruck2 = { "automobile", 11 },
    tractor = { "automobile", 11 },
    tractor2 = { "automobile", 11 },
    tractor3 = { "automobile", 11 },
    trailersmall2 = { "trailer", 4 },
    utillitruck = { "automobile", 11 },
    utillitruck2 = { "automobile", 11 },
    utillitruck3 = { "automobile", 11 },
}

for name, entry in pairs(overrides) do
    inImage[joaat(name)] = true
    classOf[joaat(name)] = entry[2]
end

local classCases = {
    [0] = "automobile", [1] = "automobile", [2] = "automobile", [3] = "automobile",
    [4] = "automobile", [5] = "automobile", [6] = "automobile", [7] = "automobile",
    [8] = "bike", [9] = "automobile", [10] = "automobile", [11] = "trailer",
    [12] = "automobile", [13] = "bike", [14] = "boat", [15] = "heli",
    [16] = "plane", [17] = "automobile", [18] = "automobile", [19] = "automobile",
    [20] = "automobile", [21] = "train", [22] = "automobile",
}

for class in pairs(classCases) do
    local hash = joaat("classmodel" .. class)
    inImage[hash] = true
    classOf[hash] = class
end

inImage[joaat("a_m_y_skater_01")] = true
notVehicle[joaat("a_m_y_skater_01")] = true

local function loadVehicleTypes()
    local src = __read("raven_core/client/functions.lua")
    local fnAt = src:find("function ESX.GetVehicleTypeClient", 1, true)
    local cut
    local from = 1
    while true do
        local s, e = src:find("\nend%)\n", from)
        if not s or s > fnAt then break end
        cut = e
        from = e
    end
    local chunk = src:sub(cut + 1):gsub("`([^`]+)`", 'joaat("%1")')
    local fn, err = load(chunk, "@raven_core/client/functions.lua")
    if not fn then error(err) end
    fn()
end

loadVehicleTypes()

test("vehicletype: alias points at the client function", function()
    eq(ESX.GetVehicleType, ESX.GetVehicleTypeClient)
end)

test("vehicletype: every override wins over its class", function()
    local count = 0
    for name, entry in pairs(overrides) do
        count = count + 1
        eq(ESX.GetVehicleTypeClient(name), entry[1], name)
    end
    eq(count, 33)
end)

test("vehicletype: Stryder override ignores case", function()
    eq(ESX.GetVehicleTypeClient("Stryder"), "automobile")
    eq(ESX.GetVehicleTypeClient("STRYDER"), "automobile")
end)

test("vehicletype: override values are valid spawn types", function()
    local valid = { automobile = true, bike = true, boat = true, heli = true, plane = true, submarine = true, trailer = true, train = true }
    for name in pairs(overrides) do
        eq(valid[ESX.GetVehicleTypeClient(name)], true, name)
    end
end)

test("vehicletype: class mapping", function()
    for class, expected in pairs(classCases) do
        eq(ESX.GetVehicleTypeClient("classmodel" .. class), expected, "class " .. class)
    end
end)

test("vehicletype: unknown model is false", function()
    eq(ESX.GetVehicleTypeClient("nosuchcar"), false)
    eq(ESX.GetVehicleTypeClient(12345), false)
end)

test("vehicletype: non-vehicle model is false", function()
    eq(ESX.GetVehicleTypeClient("a_m_y_skater_01"), false)
end)

test("vehicletype: string and number input agree", function()
    eq(ESX.GetVehicleTypeClient(joaat("policeb")), "bike")
    eq(ESX.GetVehicleTypeClient("POLICEB"), "bike")
    eq(ESX.GetVehicleTypeClient(joaat("thruster")), "heli")
    eq(ESX.GetVehicleTypeClient(joaat("classmodel14")), "boat")
end)
