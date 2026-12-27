local built

local function load(change)
    local nothing = function() end
    Config = {}
    GetConvar = function(_, default) return default end
    for _, file in ipairs({ "general", "accounts", "events", "items", "locale", "search", "weapons" }) do
        load_module(("raven_inventory/config/config.%s.lua"):format(file))
    end
    setmetatable(Config, { __index = function(_, key) return key:find("^Framework") and nothing or nil end })
    Config.FrameworkData = function() return {} end
    Config.Hooks = {}
    change(Config)
    RavenNotice = { new = function() return {} end }
    RegisterNetEvent, AddEventHandler, RegisterNUICallback, RegisterCommand, RegisterKeyMapping = nothing, nothing, nothing, nothing, nothing
    CreateThread, SetTimeout = nothing, nothing
    exports = setmetatable({}, { __call = nothing, __index = function() return {} end })
    load_module("raven_inventory/client/main.lua")
    built = {}
    for _, row in ipairs(Inv.BuildList({ inventory = {
        { name = "mat_iron", count = 1 }, { name = "sea_crab", count = 1 }, { name = "wear_radio", count = 1 }, { name = "tool_lockpick", count = 1 },
        { name = "food_bread", count = 1 }, { name = "bread", count = 1 }, { name = "material_x", count = 1 }, { name = "mat", count = 1 },
    } })) do
        built[row.name] = row.category
    end
end

test("the_first_word_of_a_name_picks_the_tab", function()
    load(function() end)
    eq(built, { mat_iron = "work", sea_crab = "work", wear_radio = "fashion", tool_lockpick = "illegal", food_bread = "items", bread = "items", material_x = "items", mat = "items" })
end)

test("a_single_item_comes_before_its_first_word", function()
    load(function(config) config.ItemCategory.mat_iron = "illegal" end)
    eq({ built.mat_iron, built.sea_crab }, { "illegal", "work" })
end)

test("a_config_without_first_words_works_as_before", function()
    load(function(config) config.PrefixCategory = nil end)
    eq({ built.mat_iron, built.tool_lockpick }, { "items", "illegal" })
end)
