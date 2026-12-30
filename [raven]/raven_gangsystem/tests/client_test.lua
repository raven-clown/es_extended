--@ What other resources on the client get: the gang with its logo, and a screen without the banner

local world

local function boot(change)
    world = { page = {}, out = {}, handlers = {}, net = {}, nui = {}, raised = {}, caller = "raven_medic" }
    GetConvar = function(_, value) return value end
    GetCurrentResourceName = function() return "raven_gangsystem" end
    GetInvokingResource = function() return world.caller end
    GetCurrentServerEndpoint = function() return "1.2.3.4:30120" end
    GetResourceState = function() return "started" end
    AddEventHandler = function(name, fn)
        world.handlers[name] = world.handlers[name] or {}
        table.insert(world.handlers[name], fn)
    end
    RegisterNetEvent = function(name, fn)
        world.net[name] = true
        if fn then AddEventHandler(name, fn) end
    end
    TriggerEvent = function(name, gang) world.raised[#world.raised + 1] = { name, gang and gang.name or false } end
    TriggerServerEvent = function() end
    CreateThread = function(fn) assert(coroutine.resume(coroutine.create(fn))) end
    Wait = function() coroutine.yield() end
    SetTimeout = function() end
    GetGameTimer = function() return 0 end
    SendNUIMessage = function(message) world.page[#world.page + 1] = message end
    SetNuiFocus, RegisterCommand, RegisterKeyMapping = function() end, function() end, function() end
    RegisterNUICallback = function(name, fn) world.nui[name] = fn end
    joaat = function(name) return name end
    json = { encode = function(value) return value end, decode = function(value) return value end }
    exports = setmetatable({}, { __call = function(_, name, fn) world.out[name] = fn end })
    Citizen, Config, ESX = nil, nil, nil
    local manifest = __read("raven_gangsystem/fxmanifest.lua")
    local function each(block, skip)
        for path in manifest:match(block .. "%s*(%b{})"):gmatch('"([^"]+)"') do
            local folder = path:match("^(.+)/%*%.lua$")
            if folder then
                for name in __list("raven_gangsystem/" .. folder):gmatch("[^\n]+") do load_module("raven_gangsystem/" .. folder .. "/" .. name) end
            elseif not path:find(skip) then
                load_module(path:sub(1, 1) == "@" and path:sub(2) or "raven_gangsystem/" .. path)
            end
        end
    end
    each("shared_scripts", "^@raven_core")
    Config.Places = {}
    Config.LogoBy = "leader"
    Config.Features.logo, Config.Features.logoUpload = true, true
    if change then change(Config) end
    RavenPoints = { add = function() end, clear = function() end, refreshBlips = function() end, input = function() end, active = function() end }
    for name, value in pairs({ FrameworkLoaded = true, FrameworkReady = true }) do Config[name] = function() return value end end
    setmetatable(Config, { __index = function(_, name) if type(name) == "string" and name:find("^Framework") then return function() end end end })
    load_module("raven_gangsystem/client/main.lua")
    local answered
    if world.nui.ready then world.nui.ready({}, function(value) answered = value end) end
    world.ready = answered
end

--@ Only a stopping resource is told by the game itself. The rest comes from the server, and the game only delivers that to a resource that
--@ registered the event
local function tell(name, ...)
    if name ~= "onClientResourceStop" and not world.net[name] then
        error(name .. " comes from the server and is not registered", 2)
    end
    for _, fn in ipairs(world.handlers[name] or {}) do fn(...) end
end

local function banners()
    local out = {}
    for _, message in ipairs(world.page) do if message.action == "banner" then out[#out + 1] = message.story and message.story.id or "none" end end
    return out
end

local function hide(by, ...)
    world.caller = by
    world.out.hideBanner(...)
end

test("the_banner_stays_away_until_everybody_who_hid_it_gives_it_back", function()
    boot()
    tell("raven_gangsystem:banner", { id = 1 }, "score")
    eq(banners(), { 1 })
    hide("raven_medic", true)
    hide("raven_core", true)
    tell("raven_gangsystem:banner", { id = 2 }, "score")
    hide("raven_medic", false)
    tell("raven_gangsystem:banner", { id = 3 }, "score")
    eq(banners(), { 1, "none", "none" })
    hide("raven_core", false)
    eq(banners(), { 1, "none", "none" })
    tell("raven_gangsystem:banner", { id = 4 }, "score")
    eq(banners(), { 1, "none", "none", 4 })
end)

test("a_resource_that_stops_gives_the_banner_back", function()
    boot()
    hide("raven_medic", true)
    hide("raven_other", true)
    tell("onClientResourceStop", "raven_medic")
    tell("raven_gangsystem:banner", { id = 1 }, "score")
    tell("onClientResourceStop", "raven_other")
    tell("raven_gangsystem:banner", { id = 2 }, "score")
    eq(banners(), { "none", "none", 2 })
end)

test("without_the_banner_the_export_is_there_and_does_nothing", function()
    boot(function(config) config.Features.banner = false end)
    hide("raven_medic", true)
    eq(banners(), {})
end)

test("a_player_who_leaves_the_character_has_no_gang_any_more", function()
    boot()
    tell("raven_gangsystem:mine", { { id = 1, type = "gang", name = "Hawks" } })
    eq(world.out.getGang().name, "Hawks")
    tell("esx:onPlayerLogout")
    eq({ world.out.getGang() or false, world.page[#world.page].action }, { false, "logout" })
    eq(world.raised, { { "raven_gangsystem:gang", "Hawks" }, { "raven_gangsystem:gang", false } })
end)

test("the_gang_of_a_player_has_a_logo_an_img_can_use", function()
    boot()
    tell("raven_gangsystem:mine", { { id = 1, type = "gang", name = "Hawks", logo = "/k3f0x9a2m7qd" }, { id = 2, type = "mc", name = "Saints", logo = "saints.png" }, { id = 3, type = "lady", name = "Orchids" } })
    eq(world.out.getGang().logo, "http://1.2.3.4:30120/raven_gangsystem/logo/k3f0x9a2m7qd.png")
    eq({ world.out.getGang("mc").logo, world.out.getGang("lady").logo }, { "https://cfx-nui-raven_gangsystem/html/logos/saints.png" })
end)
