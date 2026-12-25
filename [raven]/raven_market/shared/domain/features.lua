MarketFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features = MarketFeatures

local FLAG <const> = { true, function(value)
    return type(value) == "boolean"
end, "has to be true or false" }

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    shop = { search = FLAG, cart = FLAG, amount = FLAG, cash = FLAG, bank = FLAG },
    gangshop = { amount = FLAG, items = FLAG, money = FLAG, weapons = FLAG, vehicles = FLAG },
    welfare = { sign = FLAG, names = FLAG, take = FLAG },
    rewards = {},
}

--@ The popups, in the order their numbers travel. Only add new ones at the end
Features.POPUPS = { "shop", "gangshop", "welfare", "rewards" }

---@param raw table|nil
---@param say fun(text: string, ...: any)
---@return table<string, table|false>
function Features.read(raw, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a table, everything is turned off until it is")
        raw = { shop = false, gangshop = false, welfare = false, rewards = false }
    end
    raw = raw or {}
    for name in pairs(raw) do
        if not OPTIONS[name] then
            say("does not know %s", tostring(name))
        end
    end
    for name, options in pairs(OPTIONS) do
        local value = raw[name]
        if value ~= nil and type(value) ~= "boolean" and type(value) ~= "table" then
            say("%s has to be true, false or a table, it is turned off", name)
            value = false
        end
        local given = type(value) == "table" and value or {}
        for option in pairs(given) do
            if not options[option] then
                say("%s does not know %s", name, tostring(option))
            end
        end
        if value == false then
            out[name] = false
        else
            local entry = {}
            for option, rule in pairs(options) do
                local one = given[option]
                if one ~= nil and not rule[2](one) then
                    say("%s.%s %s, it is turned off", name, option, rule[3])
                    one = false
                elseif one == nil then
                    one = rule[1]
                end
                entry[option] = one
            end
            out[name] = entry
        end
    end
    if out.shop and not out.shop.cash and not out.shop.bank then
        say("shop has neither cash nor bank, so nobody can pay. It is turned off")
        out.shop = false
    end
    return out
end

return Features
