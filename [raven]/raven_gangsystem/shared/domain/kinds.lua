GangKinds = {}

--@ The types of config/types with everything they leave out, the switches, and the rights. Wrong values are told once and never
--@ give more than a right one would

local Kinds = GangKinds

--@ A switch that does nothing without another one
local NEEDS <const> = {
    logoLink = "logo", logoUpload = "logo", logoFee = "logo", logoWait = "logo", logoAsk = "logo", council = "window", board = "window", winrate = "story", banner = "story", stake = "story",
    carLend = "cars", carGive = "cars", carRules = "cars", carLock = "cars", carHistory = "cars",
    vaultHistory = "vault", vaultLimit = "vault", vaultAnywhere = "vault",
    bankBills = "bank", shop = "tickets", rankLog = "ranking", rankPeople = "ranking", prizes = "ranking",
}
--@ Not a word about the others, they are parts that go off with the whole
local TELL <const> = { logoLink = true, logoUpload = true, logoFee = true, logoWait = true, logoAsk = true, winrate = true, shop = true, prizes = true }

local function whole(value, least)
    return math.type(value) == "integer" and value >= least and value or nil
end

local function named(value)
    return type(value) == "string" and #value > 0 and #value <= 20 and not value:find("[^%w_%-]")
end

local function switches(given, known, say, where)
    local out = {}
    if given ~= nil and type(given) ~= "table" then
        say("%s has to be a table", where)
        return out
    end
    for name, on in pairs(given or {}) do
        if known[name] == nil then
            say("%s has a switch that does not exist: %s", where, tostring(name))
        elseif on ~= true then
            out[name] = false
        end
    end
    return out
end

local function setOf(given, rights, say, where)
    local out = {}
    if given == "all" then
        for i = 1, #rights do
            out[rights[i].name] = true
        end
        return out
    end
    if given ~= nil and type(given) ~= "table" then
        say("%s has to be \"all\" or a list of rights", where)
        return out
    end
    for _, name in ipairs(given or {}) do
        if rights.known[name] then
            out[name] = true
        else
            say("%s has a right that does not exist: %s", where, tostring(name))
        end
    end
    return out
end

local function cards(given, say, where)
    if given == nil then
        return nil
    end
    local out = {}
    for item, count in pairs(type(given) == "table" and given or {}) do
        if type(item) == "string" and whole(count, 1) then
            out[item] = count
        else
            say("%s has to look like { gang_card = 1 }", where)
        end
    end
    return next(out) and out or nil
end

local function job(given, say, where)
    if given == nil then
        return nil
    end
    if type(given) ~= "table" or type(given.name) ~= "string" then
        say("%s has to look like { name = \"ballas\", grade = 0 }", where)
        return nil
    end
    return { name = given.name, grade = whole(given.grade, 0) or 0, leave = type(given.leave) == "string" and given.leave or "unemployed" }
end

local function tiers(list, known, say, where)
    local out, of = {}, {}
    for _, given in ipairs(type(list) == "table" and list or {}) do
        local name = type(given) == "table" and given.name
        if type(name) ~= "string" or #name == 0 or #name > 20 or of[name] then
            say("%s has a tier without a name of its own", where)
        else
            local spot = ("%s, tier %s"):format(where, name)
            local most = whole(given.members, 1)
            if not most then
                say("%s: members has to be a whole number from 1", spot)
            end
            if given.cars ~= nil and not whole(given.cars, 0) then
                say("%s: cars has to be a whole number, no vehicles until it is", spot)
            end
            if given.vault ~= nil and not whole(given.vault, 0) then
                say("%s: vault has to be a whole number, the vaults have the size they start with until it is", spot)
            end
            for _, key in ipairs({ "shop", "welfare" }) do
                if given[key] ~= nil and not whole(given[key], 0) then
                    say("%s: %s has to be a whole number, 0 is used", spot, key)
                end
            end
            out[#out + 1] = {
                name = name,
                members = most or 1,
                reserve = whole(given.reserve, 0) or 0,
                cars = given.cars ~= nil and (whole(given.cars, 0) or 0) or nil,
                vault = whole(given.vault, 0) or 0,
                shop = whole(given.shop, 0) or 0,
                welfare = whole(given.welfare, 0) or 0,
                color = given.color,
                features = switches(given.features, known, say, spot),
                fields = GangFields.read(given.fields, say, spot .. ", fields"),
                cards = cards(given.cards, say, spot .. ", cards"),
                job = job(given.job, say, spot .. ", job"),
            }
            of[name] = #out
        end
    end
    return out, of
end

local function ranks(list, rights, say, where)
    local out, of = {}, {}
    for _, given in ipairs(type(list) == "table" and list or {}) do
        local name = type(given) == "table" and given.name
        if not named(name) or of[name] then
            say("%s has a rank without a name of its own", where)
        else
            out[#out + 1] = {
                name = name,
                label = type(given.label) == "string" and given.label or name,
                rights = setOf(given.rights, rights, say, ("%s, rank %s"):format(where, name)),
            }
            of[name] = #out
        end
    end
    return out, of
end

--@ The vaults of a type: { { name, least } }, least is the number of the lowest rank that opens it, nil is every rank
local function vaults(list, rankOf, say, where)
    local out, of = {}, {}
    if list ~= nil and type(list) ~= "table" then
        say("%s has to be a list like { { name = \"gang\" } }", where)
        return out, of
    end
    for _, given in ipairs(list or {}) do
        local name = type(given) == "table" and given.name
        if type(name) ~= "string" or name == "" or of[name] then
            say("%s has a vault without a name of its own", where)
        else
            local least = nil
            if given.least ~= nil then
                least = rankOf[given.least]
                if not least then
                    say("%s: %s has a least that is no rank, only the leader opens it until it is", where, name)
                    least = 1
                end
            end
            out[#out + 1] = { name = name, least = least }
            of[name] = #out
        end
    end
    return out, of
end

--@ The resources a right needs, all of them have to run
local function resources(given)
    if type(given) ~= "table" then
        given = { given }
    end
    local count, out = 0, {}
    for _ in pairs(given) do
        count = count + 1
    end
    --@ A gap or a key with a name is one entry less here, a name must not get lost
    for i = 1, count do
        local name = given[i]
        if type(name) ~= "string" or name == "" then
            return nil
        end
        out[i] = name
    end
    return count > 0 and out or nil
end

local function rightsOf(list, features, say)
    local out = { known = {}, index = {} }
    for _, given in ipairs(type(list) == "table" and list or {}) do
        if type(given) ~= "table" or not named(given.name) then
            say("Config.Rights has an entry without a name of its own")
        elseif out.known[given.name] then
            say("Config.Rights has %s twice, only the first one counts", given.name)
        elseif #out >= 48 then
            say("Config.Rights has more than 48 rights, %s is left out", given.name)
        elseif given.feature ~= nil and features[given.feature] == nil then
            say("Config.Rights: %s has a feature that does not exist: %s", given.name, tostring(given.feature))
        elseif given.resource ~= nil and not resources(given.resource) then
            say("Config.Rights: resource of %s has to be a name or a list of names", given.name)
        else
            out[#out + 1] = {
                name = given.name, group = given.group, label = given.label, feature = given.feature, whole = NEEDS[given.feature],
                resources = given.resource ~= nil and resources(given.resource) or {},
            }
            out.known[given.name] = true
            out.index[given.name] = #out
        end
    end
    return out
end

---@param config table Config with Features, Rights, Defaults and Types
---@return table kinds { list, of, features, rights }, string[] problems
function Kinds.build(config)
    local problems = {}
    local function say(text, ...)
        problems[#problems + 1] = select("#", ...) > 0 and text:format(...) or text
    end

    local features = {}
    for name, on in pairs(config.Features) do
        if type(on) ~= "boolean" then
            say("Config.Features.%s has to be true or false, it is off", tostring(name))
        end
        features[name] = on == true
    end
    for name, other in pairs(NEEDS) do
        if features[name] and not features[other] then
            features[name] = false
            if TELL[name] then
                say("Config.Features.%s does nothing without %s, it is off", name, other)
            end
        end
    end

    local rights = rightsOf(config.Rights, features, say)
    local base = config.Defaults or {}
    --@ asks: the fields that wait for the council somewhere. rules: whether a field has a price, days or a yes at all
    local kinds = { list = {}, of = {}, features = features, rights = rights, asks = {}, rules = false }
    --@ Read once, so a mistake in what every type shares is told once
    local fields = GangFields.read(config.Fields, say, "Config.Fields")
    GangFields.checkOld(config, fields, features, say)
    local idle = {}
    local shop = type(config.Shop) == "table" and config.Shop or {}
    local goods = GangGoods.shop(shop.goods, say, "Config.Shop.goods", shop.garage)
    local welfare = config.Welfare ~= nil and GangWelfare.read(config.Welfare, nil, say, "Config.Welfare") or nil
    local won = type(config.Prizes) == "table" and config.Prizes or {}
    local prizes = GangRanking.prizes(won.places, say, "Config.Prizes.places", won.garage)
    for _, entry in ipairs(config.Types or {}) do
        local name, def = entry.name, entry.def
        local where = ("config/types: %s"):format(tostring(name))
        if not named(name) or type(def) ~= "table" then
            say("%s needs a name of letters, numbers, _ and -, and a table", where)
        elseif kinds.of[name] then
            say("%s is there twice", where)
        else
            local function take(key)
                if def[key] ~= nil then
                    return def[key]
                end
                return base[key]
            end
            local kind = {
                name = name,
                index = #kinds.list + 1,
                label = tostring(take("label") or name),
                most = whole(take("most"), 0),
                require = type(take("require")) == "table" and take("require") or nil,
                features = switches(take("features"), features, say, where),
                reserve = setOf(take("reserve"), rights, say, where .. ", reserve"),
                cards = cards(take("cards"), say, where .. ", cards"),
                job = job(take("job"), say, where .. ", job"),
            }
            if take("require") ~= nil and not kind.require then
                say("%s: require has to be a table, nobody can join until it is", where)
                kind.closed = true
            end
            if take("most") ~= nil and not kind.most then
                say("%s: most has to be a whole number, no more gangs of this type until it is", where)
                kind.most = 0
            end
            kind.tiers, kind.tierOf = tiers(take("tiers"), features, say, where)
            local own = GangFields.read(take("fields"), say, where .. ", fields")
            for _, tier in ipairs(kind.tiers) do
                tier.fields = GangFields.rules(config, function(switch)
                    return Kinds.on(kinds, switch, kind, tier)
                end, function(field)
                    if not idle[field] then
                        idle[field] = true
                        say("%s: the price, days or ask of %s in Config.Fields, or in the fields of the type or tier, do nothing. Members do not change it without by = \"gang\"", where, field)
                    end
                end, fields, own, tier.fields)
                for field, rule in pairs(tier.fields) do
                    if field ~= "logo" or Kinds.on(kinds, "logo", kind, tier) then
                        kinds.asks[field] = kinds.asks[field] or rule.ask
                        kinds.rules = kinds.rules or rule.price ~= nil or rule.days ~= nil or rule.ask ~= nil
                    end
                end
            end
            kind.ranks, kind.rankOf = ranks(take("ranks"), rights, say, where)
            kind.vaults, kind.vaultOf = vaults(take("vaults"), kind.rankOf, say, where .. ", vaults")
            kind.shop, kind.welfare, kind.prizes = goods, welfare, prizes
            if take("prizes") ~= nil then
                kind.prizes = GangRanking.prizes(take("prizes"), say, where .. ", prizes", won.garage)
            end
            if take("shop") ~= nil then
                kind.shop = GangGoods.shop(take("shop"), say, where .. ", shop", shop.garage)
            end
            if take("welfare") ~= nil then
                kind.welfare = GangWelfare.read(take("welfare"), config.Welfare, say, where .. ", welfare")
            end
            if #kind.tiers == 0 then
                say("%s has no tier and is left out", where)
            elseif #kind.ranks < 2 then
                say("%s needs two ranks or more and is left out", where)
            else
                kinds.list[kind.index] = kind
                kinds.of[name] = kind
            end
        end
    end
    if #kinds.list == 0 then
        say("there is no type in config/types")
    end
    return kinds, problems
end

--@ A tier that was taken out of the config counts as the last one, the one with the least
function Kinds.tier(kind, name)
    return kind.tiers[kind.tierOf[name] or #kind.tiers]
end

---@param kind table|nil, tier table|nil
---@return boolean
function Kinds.on(kinds, feature, kind, tier)
    return kinds.features[feature] == true and not (kind and kind.features[feature] == false) and not (tier and tier.features[feature] == false)
end

--@ Whether everything a right is for is on and runs. Without a type and tier it counts for the whole server
---@param right table An entry of kinds.rights
---@param running fun(resource: string): boolean
function Kinds.live(kinds, right, kind, tier, running)
    if right.feature and not Kinds.on(kinds, right.feature, kind, tier) or right.whole and not Kinds.on(kinds, right.whole, kind, tier) then
        return false
    end
    for i = 1, #right.resources do
        if not running(right.resources[i]) then
            return false
        end
    end
    return true
end

--@ Whether a right means anything for this type and tier now
---@param running fun(resource: string): boolean
function Kinds.has(kinds, name, kind, tier, running)
    local right = kinds.rights[kinds.rights.index[name] or 0]
    return right ~= nil and Kinds.live(kinds, right, kind, tier, running)
end

return Kinds
