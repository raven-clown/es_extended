MarketBook = {}

--@ Reads the config. The server and the client read the same files and get the same numbers, so only numbers travel between them

local Things, Features, Goods, Places = RavenThings, MarketFeatures, MarketGoods, MarketPlaces

local function sorted(list)
    local names = {}
    for name in pairs(type(list) == "table" and list or {}) do
        if type(name) == "string" then
            names[#names + 1] = name
        end
    end
    table.sort(names, Things.before)
    return names
end

---@param config table
---@param warn? fun(what: string, text: string)
---@return table book { features, shops = { shop, gangshop }, places, byName, money = { cash, bank } }
function MarketBook.new(config, warn)
    local self = { shops = { shop = {}, gangshop = {} }, places = {}, byName = {} }

    local function sayer(what)
        return function(text, ...)
            if warn then
                warn(what, select("#", ...) > 0 and text:format(...) or text)
            end
        end
    end

    self.features = Features.read(config.Features, sayer("Config.Features"))
    local features = self.features

    local pay = type(config.Pay) == "table" and config.Pay or {}
    self.money = { cash = "money", bank = "bank" }
    for _, way in ipairs({ "cash", "bank" }) do
        if type(pay[way]) == "string" then
            self.money[way] = pay[way]
        elseif pay[way] ~= nil then
            sayer("Config.Pay")("%s has to name an account, \"%s\" is used", way, self.money[way])
        end
    end
    local base = { pay = { cash = features.shop and features.shop.cash or false, bank = features.shop and features.shop.bank or false }, amount = features.shop and features.shop.amount }
    base.tax = Goods.tax(pay.tax, 0, sayer("Config.Pay"))
    if not base.tax then
        base.pay.bank, base.tax = false, 0
    end

    for _, name in ipairs(features.shop and sorted(config.Shops) or {}) do
        self.shops.shop[name] = Goods.shop(name, config.Shops[name], base, sayer("shop " .. name))
    end
    for _, name in ipairs(features.gangshop and sorted(config.GangShops) or {}) do
        self.shops.gangshop[name] = Goods.gangShop(name, config.GangShops[name], features.gangshop, config.Garage and config.Garage.garage, sayer("gang shop " .. name))
    end

    local key = type(config.Interact) == "table" and type(config.Interact.key) == "string" and config.Interact.key:upper() or "E"
    for i, raw in ipairs(type(config.Places) == "table" and config.Places or {}) do
        local say = sayer("Config.Places " .. i)
        local place = Places.read(raw, i, features, self.shops, key, say)
        if place and self.byName[place.name] then
            say("the name %s is there twice, it is left out", place.name)
        elseif place then
            --@ By the place in the config, so a place that is left out moves no other one
            self.places[i], self.byName[place.name] = place, place
        end
    end

    --@ The places in the order of the config
    self.list = {}
    for i = 1, type(config.Places) == "table" and #config.Places or 0 do
        self.list[#self.list + 1] = self.places[i]
    end

    --@ The pages of the gang window the places stand in for. The rewards only when somebody without a gang gets to theirs as well
    ---@return string[] parts "shop", "welfare", "rewards"
    function self.parts()
        local has, out = {}, {}
        for _, place in ipairs(self.list) do
            if place.popup == "gangshop" then
                has.shop = true
            elseif place.popup == "welfare" then
                has.welfare = true
            elseif Places.alone(place) and not place.jobs and not place.duty then
                has.rewards = true
            end
        end
        for _, part in ipairs({ "shop", "welfare", "rewards" }) do
            out[#out + 1] = has[part] and part or nil
        end
        return out
    end

    --@ Whether something here needs raven_gangsystem
    function self.gangs()
        if features.gangshop or features.welfare or features.rewards then
            return true
        end
        for _, place in ipairs(self.list) do
            if place.gangs or place.types then
                return true
            end
        end
        return false
    end

    return self
end

return MarketBook
