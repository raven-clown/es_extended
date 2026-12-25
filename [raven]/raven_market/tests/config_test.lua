--@ The config as it is shipped: nothing in it is wrong, and every text the code asks for is there

function vector3(x, y, z)
    return { x = x, y = y, z = z }
end
function GetConvar(_, value)
    return value
end

for _, file in ipairs({ "row", "things" }) do
    load_module(("raven_lib/shared/domain/%s.lua"):format(file))
end
for _, file in ipairs({ "general", "locale", "events", "features", "places" }) do
    load_module(("raven_market/config/config.%s.lua"):format(file))
end
for _, file in ipairs({ "shops", "gangs" }) do
    load_module(("raven_market/config/goods/%s.lua"):format(file))
end
for _, file in ipairs({ "features", "price", "goods", "cart", "places", "wire", "book" }) do
    load_module(("raven_market/shared/domain/%s.lua"):format(file))
end

test("the shipped config has no mistakes", function()
    local said = {}
    local book = MarketBook.new(Config, function(what, text)
        said[#said + 1] = what .. ": " .. text
    end)
    eq(said, {})
    eq(#book.list, #Config.Places)
end)

test("every kind of log has a switch, and every key in the code a text", function()
    local L, seen = Config.Locale, 0
    for _, file in ipairs({ "server/desk", "server/shop", "server/orders", "server/exports", "shared/domain/places" }) do
        local code = __read(("raven_market/%s.lua"):format(file))
        for title in code:gmatch('FrameworkLog%("([^"]+)"') do
            eq(Config.Logs[title] ~= nil, true, title)
            seen = seen + 1
        end
        for key in code:gmatch('return [^\n]-false, "([%l_]+)"') do
            eq(type(L[key]), "string", key)
            seen = seen + 1
        end
        for key in code:gmatch('return nil, "([%l_]+)"') do
            eq(type(L[key]), "string", key)
        end
    end
    eq(seen > 30, true)
    for _, popup in ipairs(MarketFeatures.POPUPS) do
        eq(type(L["press_" .. popup]), "string", popup)
    end
end)
