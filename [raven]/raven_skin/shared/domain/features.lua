SkinFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features = SkinFeatures

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    creation = {},
    shops = { cash = true, bank = true },
    view = { turn = true, zoom = true, light = true, people = true },
    search = {},
    wardrobe = { save = true, buy = true, send = true },
    locks = { show = true, guard = true },
    staff = {},
}

---@param raw table|nil
---@param say fun(text: string, ...: any)
---@return table<string, table|false>
function Features.read(raw, say)
    local out = {}
    if raw ~= nil and type(raw) ~= "table" then
        say("has to be a table, everything is turned off until it is")
        for name in pairs(OPTIONS) do
            out[name] = false
        end
        return out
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
        if value == false then
            out[name] = false
        else
            local given, entry = type(value) == "table" and value or {}, {}
            for option in pairs(given) do
                if options[option] == nil then
                    say("%s does not know %s", name, tostring(option))
                end
            end
            for option, usual in pairs(options) do
                local one = given[option]
                if one ~= nil and type(one) ~= "boolean" then
                    say("%s.%s has to be true or false, it is turned off", name, option)
                    one = false
                elseif one == nil then
                    one = usual
                end
                entry[option] = one
            end
            out[name] = entry
        end
    end
    if out.shops and not out.shops.cash and not out.shops.bank then
        say("shops has neither cash nor bank, so nobody can pay. It is turned off")
        out.shops = false
    end
    return out
end

return Features
