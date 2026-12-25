GangFields = {}

--@ Who changes the name, tag, colour, badge and logo of a gang, what it costs, how long the next change waits, and whether the
--@ council looks at it first

local Fields = GangFields

Fields.LIST = { "name", "tag", "color", "shape", "logo" }
--@ Money of a player goes first: it is given back at once when the account of the gang has not enough
Fields.ACCOUNTS = { "money", "bank", "black_money", "gang" }

--@ What counts for a field nobody wrote anything about
local BASE <const> = { name = "council", tag = "council", color = "council", shape = "gang", logo = "gang" }
local WHO <const> = { council = true, gang = true, nobody = true }
local FROM <const> = {}
for _, name in ipairs(Fields.ACCOUNTS) do
    FROM[name] = true
end

---@return boolean
function Fields.known(name)
    return BASE[name] ~= nil
end

local PARTS <const> = {
    price = { "a whole number from 0", function(value)
        return math.type(value) == "integer" and value >= 0 and value <= 1000000000000
    end },
    from = { "\"gang\", \"money\", \"bank\" or \"black_money\"", function(value)
        return FROM[value] == true
    end },
    days = { "a number from 0 to 3650", function(value)
        return type(value) == "number" and value >= 0 and value <= 3650
    end },
    ask = { "true or false", function(value)
        return type(value) == "boolean"
    end },
}

--@ One line of the config. shut: something in it is wrong, so members do not change the field until it is right
local function line(given, say, where)
    if type(given) ~= "table" then
        given = { by = given }
    end
    local out = {}
    for key, value in pairs(given) do
        local part = PARTS[key]
        if key == "by" then
            out.by = WHO[value] and value or "nobody"
            if not WHO[value] then
                say("%s has to be \"council\", \"gang\" or \"nobody\", nobody changes it until it is", where)
            end
        elseif not part then
            say("%s has something that does not exist: %s. Members do not change it until it is right", where, tostring(key))
            out.shut = true
        elseif part[2](value) then
            out[key] = value
        else
            say("%s: %s has to be %s. Members do not change it until it is right", where, key, part[1])
            out.shut = true
        end
    end
    if out.by and out.by ~= "gang" and ((out.price or 0) > 0 or out.days or out.ask) then
        say("%s: price, days and ask only count for members, with by = \"gang\"", where)
    end
    return out
end

---@param given table|nil { [field] = "council" or { by, price, from, days, ask } }
---@param say fun(text: string, ...)
---@return table<string, table> lines Only what was given
function Fields.read(given, say, where)
    local out = {}
    if given == nil then
        return out
    elseif type(given) ~= "table" then
        say("%s has to be a table, only the council changes a gang until it is", where)
        for name in pairs(BASE) do
            out[name] = { shut = true }
        end
        return out
    end
    for name, value in pairs(given) do
        if BASE[name] then
            out[name] = line(value, say, ("%s.%s"):format(where, tostring(name)))
        else
            say("%s has a field that does not exist: %s", where, tostring(name))
        end
    end
    return out
end

--@ The settings logos had before Config.Fields: LogoBy, three switches and the numbers in Config.Logo
---@param on fun(switch: string): boolean
local function before(config, on)
    local logo = type(config.Logo) == "table" and config.Logo or {}
    return {
        by = (config.LogoBy == nil or config.LogoBy == "leader") and "gang" or "council",
        price = on("logoFee") and (logo.price or 25000) or nil, from = logo.from, days = on("logoWait") and (logo.days or 7) or nil, ask = on("logoAsk") or nil,
    }
end

--@ What is wrong with them, and which of them do nothing any more
---@param lines table What Config.Fields says
---@param features table<string, boolean>
function Fields.checkOld(config, lines, features, say)
    local by = config.LogoBy
    if lines.logo then
        if by ~= nil then
            say("Config.LogoBy does nothing with logo in Config.Fields")
        end
        for _, name in ipairs({ "logoFee", "logoWait", "logoAsk" }) do
            if features[name] then
                say("Config.Features.%s does nothing with logo in Config.Fields, say it there", name)
            end
        end
    elseif by ~= nil and by ~= "council" and by ~= "leader" then
        say("Config.LogoBy has to be \"council\" or \"leader\", \"council\" is used")
    end
end

--@ The rules of one tier. What stands later goes over what stands before it
---@param config table Config, for the settings of before
---@param on fun(switch: string): boolean For this type and tier
---@param idle fun(field: string) Told a field with a price, days or ask that do nothing, because members do not change it
---@param ... table<string, table> From Fields.read: of the server, the type and the tier
---@return table<string, table> rules { [field] = { by, price, from, days, ask } }, the rest is only there for by = "gang"
function Fields.rules(config, on, idle, ...)
    local out = {}
    for name, by in pairs(BASE) do
        local all, named, more = { by = by }, 0, 0
        for i = 1, select("#", ...) do
            local given = select(i, ...)[name]
            if i == 1 and name == "logo" and not given then
                given = before(config, on)
            end
            for key, value in pairs(given or {}) do
                all[key] = value
                if key == "by" then
                    named = i
                elseif value and value ~= 0 then
                    more = i
                end
            end
        end
        if all.by ~= "gang" and more > named and not all.shut then
            idle(name)
        end
        if all.by == "gang" and all.shut then
            all.by = "council"
        end
        local rule = { by = all.by }
        if all.by == "gang" then
            rule.price = (all.price or 0) > 0 and all.price or nil
            rule.from = rule.price and (all.from or "gang") or nil
            rule.days, rule.ask = all.days, all.ask or nil
        end
        out[name] = rule
    end
    return out
end

--@ What some fields cost together
---@param rules table From Fields.rules
---@param names table<string, any> The fields as keys
---@return table|nil bill { [account] = price, fields = "name,logo" } with what the gang pays for in fields, nil when it is free
function Fields.bill(rules, names)
    local out = {}
    for _, name in ipairs(Fields.LIST) do
        local rule = names[name] ~= nil and rules[name] or {}
        if rule.price then
            out[rule.from] = (out[rule.from] or 0) + rule.price
            if rule.from == "gang" then
                out.fields = (out.fields and out.fields .. "," or "") .. name
            end
        end
    end
    return next(out) and out or nil
end

--@ Until when something can not be changed again
---@return integer|nil till
function Fields.waits(changed, days, now)
    local till = changed and changed + math.floor(days * 86400)
    return till and till > now and till or nil
end

return Fields
