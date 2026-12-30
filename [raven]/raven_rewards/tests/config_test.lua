--@ The config as it is shipped: nothing in it is wrong, and every text the code asks for is there

function GetConvar(_, value)
    return value
end

for _, file in ipairs({ "row", "things" }) do
    load_module(("raven_lib/shared/domain/%s.lua"):format(file))
end
for _, file in ipairs({ "general", "locale", "events", "features", "rewards" }) do
    load_module(("raven_rewards/config/config.%s.lua"):format(file))
end
for _, file in ipairs({ "days", "features", "book", "rules", "wire" }) do
    load_module(("raven_rewards/shared/domain/%s.lua"):format(file))
end

test("the shipped config has no mistakes", function()
    local said = {}
    local book = RewardBook.new(Config, function(what, text)
        said[#said + 1] = what .. ": " .. text
    end)
    eq(said, {})
    eq({ #book.today.list, #book.calendar[0].list, #book.calendar[1].list, #book.streak.list }, { #Config.Today, #Config.Calendar.normal, #Config.Calendar.premium, #Config.Streak.steps })
    eq({ book.features.idle, book.least }, { false, 0 })
end)

test("every kind of log has a switch, and every key in the code a text", function()
    local L, seen = Config.Locale, 0
    for _, file in ipairs({ "server/desk", "server/claims", "server/people", "server/hands", "server/exports", "client/main", "client/window", "shared/domain/rules", "config/functions/config.framework.server" }) do
        local code = __read(("raven_rewards/%s.lua"):format(file))
        for title in code:gmatch('FrameworkLog%("([^"]+)"') do
            eq(Config.Logs[title] ~= nil, true, title)
            seen = seen + 1
        end
        for _, shape in ipairs({ 'false, "([%l_]+)"', 'return nil, "([%l_]+)"', 'FrameworkNotify%([^\n"]-"([%l_]+)"', 'return "([%l]+_[%l_]+)"' }) do
            for key in code:gmatch(shape) do
                eq(type(L[key]), "string", file .. " " .. key)
                seen = seen + 1
            end
        end
    end
    assert(seen > 20, seen)
end)

test("the page has every text it asks for, and none that nobody reads", function()
    local ui, used = Config.Locale.ui, {}
    for _, file in ipairs({ "components/Board.svelte", "components/Calendar.svelte", "components/Today.svelte", "components/Streak.svelte", "components/Tip.svelte", "components/Close.svelte", "lib/ui.svelte.js" }) do
        local code = __read("raven_rewards/web/src/" .. file)
        for key in code:gmatch('"([%l_]+)"') do
            if ui[key] then
                used[key] = true
            end
        end
        for _, shape in ipairs({ '[^%w]t%("([%l_]+)"%)', '[^%w]say%("([%l_]+)"' }) do
            for key in code:gmatch(shape) do
                eq(type(ui[key]), "string", file .. " " .. key)
            end
        end
    end
    --@ The slip asks for these by the state of a reward
    used.ready, used.taken, used.waits = true, true, true
    for key in pairs(ui) do
        eq(used[key], true, key)
    end
end)
