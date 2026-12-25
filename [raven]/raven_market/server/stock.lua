MarketStock = {}

--@ The config as the server reads it, and which of its goods the server does not have

local Stock = MarketStock

Stock.book = MarketBook.new(Config, function(what, text)
    Console.warning("config", "%s: %s", what, text)
end)

local shops <const> = Stock.book.shops
local gone = {}

---@return boolean
function Stock.has(good)
    return not gone[good]
end

--@ The numbers of the goods the popup leaves out
---@return integer[]
function Stock.missing(shop)
    local out = {}
    for _, good in ipairs(shop.goods) do
        if gone[good] then
            out[#out + 1] = good.n
        end
    end
    return out
end

function Stock.look()
    local before = gone
    gone = {}
    for popup, list in pairs(shops) do
        for name, shop in pairs(list) do
            for good in pairs(Config.FrameworkUnknown(shop.goods)) do
                gone[good] = true
                if not before[good] then
                    Console.warning("config", "%s %s sells %s, which the server does not have. It is left out", popup == "shop" and "shop" or "gang shop", name, good.name)
                end
            end
        end
    end
end

return Stock
