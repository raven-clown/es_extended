--@ The config as it is shipped: nothing in it is wrong, and every text the code asks for is there

function vector3(x, y, z)
    return { x = x, y = y, z = z }
end
function vector4(x, y, z, w)
    return { x = x, y = y, z = z, w = w }
end

load_module("raven_lib/shared/domain/things.lua")
for _, file in ipairs({ "general", "locale", "events", "features", "destinations", "points" }) do
    load_module(("raven_travel/config/config.%s.lua"):format(file))
end
for _, file in ipairs({ "features", "book", "rules", "wire" }) do
    load_module(("raven_travel/shared/domain/%s.lua"):format(file))
end

test("the shipped config has no mistakes", function()
    local said, count = {}, 0
    local book = TravelBook.new(Config, function(what, text)
        said[#said + 1] = what .. ": " .. text
    end)
    for _, zone in ipairs(Config.Zones) do
        count = count + #zone.list
    end
    eq(said, {})
    eq({ #book.list, #book.zones, #book.points, book.features.anywhere }, { count, #Config.Zones, #Config.Points, false })
end)

--@ Words after an or that are no reason
local KINDS <const> = { error = true, item = true, leave = true, dimension = true, info = true, default = true, room = true }

test("every reason has a text, and every kind of log a switch", function()
    local L, seen = Config.Locale, 0
    for _, list in ipairs({ TravelRules.WHY, TravelFeatures.BLOCKS }) do
        for _, key in ipairs(list) do
            eq(type(L[key]), "string", key)
        end
    end
    for _, file in ipairs({ "server/desk", "server/trips", "server/exports", "client/main", "client/window", "client/journey", "config/functions/config.framework.server" }) do
        local code = __read(("raven_travel/%s.lua"):format(file))
        for title in code:gmatch('FrameworkLog%("([^"]+)"') do
            eq(Config.Logs[title] ~= nil, true, title)
            seen = seen + 1
        end
        for _, shape in ipairs({ 'false, "([%l_]+)"', 'stop%(trip, "([%l_]+)"', 'why = "([%l_]+)"', 'FrameworkNotify%([^\n"]-"([%l_]+)"', 'L%.([%l_]+)', 'or "([%l_]+)"' }) do
            for key in code:gmatch(shape) do
                eq(L[key] ~= nil or KINDS[key], true, file .. " " .. key)
                seen = seen + 1
            end
        end
    end
    assert(seen > 30, seen)
end)

test("the page has every text it asks for, and none that nobody reads", function()
    local ui, used = Config.Locale.ui, {}
    for _, file in ipairs({ "components/Board.svelte", "components/Place.svelte", "components/Close.svelte", "components/Trip.svelte" }) do
        local code = __read("raven_travel/web/src/" .. file)
        for _, shape in ipairs({ '[^%w]t%("([%l_]+)"%)', '[^%w]say%("([%l_]+)"', 'locale%.([%l_]+)' }) do
            for key in code:gmatch(shape) do
                eq(type(ui[key]), "string", file .. " " .. key)
                used[key] = true
            end
        end
    end
    for key in pairs(ui) do
        eq(used[key], true, key)
    end
end)
