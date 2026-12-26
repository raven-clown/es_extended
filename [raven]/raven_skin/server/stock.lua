SkinStock = {}

--@ The book of the config and every lock, those of the config and those staff made in the game

local Stock, Locks, Who, Parts = SkinStock, SkinLocks, SkinWho, SkinParts

local book <const> = SkinBook.new(Config, function(text)
    Console.warning("config", "%s", text)
end)
local locks <const> = Locks.new()
locks:fix(book.locks)

Stock.book, Stock.locks = book, locks

--@ False until the locks of the staff menu were read. Nothing is sold before that, a locked piece could slip through
Stock.ready = not book.features.locks

function Stock.load()
    if not book.features.locks then
        return
    end
    for _, row in ipairs(Config.DatabaseLocks()) do
        local part, who = Parts.byName[row.part], Who.unpack(row.who)
        if part and part.piece and row.id then
            --@ A rule that can not be read keeps the piece locked
            row.who = who or { { kind = "nobody" } }
            locks:set(row)
        end
    end
    Stock.ready = true
end

--@ The first locked piece among these clothes
---@param player table of Config.FrameworkPlayer
---@param skin table<string, integer>
---@param parts table[]|nil Only these parts
---@return table|nil found
function Stock.refuses(player, sex, skin, parts)
    if not book.features.locks then
        return nil
    end
    return locks:refuses(player, sex, skin, parts)
end

return Stock
