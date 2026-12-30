--@ The config as it is shipped: nothing in it is wrong, and every text the code asks for is there

function vector3(x, y, z)
    return { x = x, y = y, z = z }
end
function GetConvar(_, usual)
    return usual
end

load_module("raven_lib/shared/domain/things.lua")
for _, file in ipairs({ "general", "locale", "events", "features", "buttons", "banners", "schedule", "news" }) do
    load_module(("raven_hub/config/config.%s.lua"):format(file))
end
for _, file in ipairs({ "features", "book" }) do
    load_module(("raven_hub/shared/domain/%s.lua"):format(file))
end

local book

test("the shipped config has no mistakes", function()
    local said, count = {}, 0
    book = HubBook.new(Config, function(what, text)
        said[#said + 1] = what .. ": " .. text
    end)
    for _, page in ipairs(Config.Categories) do
        count = count + #page.buttons
    end
    local read = 0
    for _, page in ipairs(book.categories) do
        read = read + #page.buttons
    end
    eq(said, {})
    eq({ read, #book.categories, #book.banners, #book.events, #book.news, #book.settings, #book.services, #book.rail }, { count, #Config.Categories, #Config.Banners, #Config.Schedule, #Config.News, #Config.Settings, #Config.Duty, #Config.Rail })
end)

test("what the buttons open is there in the scripts of the suite", function()
    local seen = 0
    local function look(action)
        if action and action.kind == "export" then
            local found
            for _, file in ipairs({ "main", "view", "exports" }) do
                local ok, code = pcall(__read, ("%s/client/%s.lua"):format(action.resource, file))
                found = found or ok and code:find(('exports("%s"'):format(action.name), 1, true) ~= nil
            end
            eq(found, true, action.resource .. " " .. action.name)
            seen = seen + 1
        end
    end
    for _, page in ipairs(book.categories) do
        for _, button in ipairs(page.buttons) do
            look(button.action)
        end
    end
    for _, list in ipairs({ book.banners, book.events, book.settings, { book.battles } }) do
        for _, entry in ipairs(list) do
            look(entry.action)
        end
    end
    assert(seen > 12, seen)
end)

test("the server and the client have every text they ask for, and none that nobody reads", function()
    local L, used = Config.Locale, { ui = true }
    for _, file in ipairs({ "main", "window", "buttons" }) do
        local code = __read(("raven_hub/client/%s.lua"):format(file))
        for _, shape in ipairs({ "L%.([%l_]+)", 'tell%("([%l_]+)"', 'or "([%l_]+)"' }) do
            for key in code:gmatch(shape) do
                eq(L[key] ~= nil, true, file .. " " .. key)
                used[key] = true
            end
        end
    end
    for key in pairs(L) do
        eq(used[key], true, key)
    end
end)

test("the page has every text it asks for, and none that nobody reads", function()
    local ui, used = Config.Locale.ui, {}
    for name in pairs(HubBook.RAIL) do
        eq(type(ui[name]), "string", name)
        used[name] = true
    end
    for _, file in ipairs({ "components/Board", "components/Banners", "components/Buttons", "components/Close", "components/Events", "components/News", "components/Profile", "components/Rail", "components/Report", "components/Settings", "lib/ui" }) do
        local code = __read("raven_hub/web/src/" .. file .. (file == "lib/ui" and ".svelte.js" or ".svelte"))
        for _, shape in ipairs({ '[^%w]t%("([%l_]+)"%)', '[^%w]say%("([%l_]+)"', "locale%.([%l_]+)" }) do
            for key in code:gmatch(shape) do
                eq(ui[key] ~= nil, true, file .. " " .. key)
                used[key] = true
            end
        end
    end
    for key in pairs(ui) do
        eq(used[key], true, key)
    end
    eq(#ui.days, 7)
end)

test("the page draws every icon a config can name", function()
    local code = __read("raven_hub/web/src/components/Icon.svelte")
    for name in pairs(HubBook.ICONS) do
        eq(code:find("\n    " .. name .. ": \"", 1, true) ~= nil, true, name)
    end
end)
