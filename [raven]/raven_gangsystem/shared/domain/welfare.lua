GangWelfare = {}

--@ The welfare of a gang: rounds, who can sign, and which levels open with how many signatures

local Welfare, Goods = GangWelfare, GangGoods
local ROUNDS <const> = { once = true, week = true, month = true }
local NEVER <const> = 3650

---@param given table|nil Of the type
---@param base table|nil Config.Welfare, for what the type leaves out
---@return table|nil plan { round, days, levels = { { signs, goods }, ... } }, nil without a level
function Welfare.read(given, base, say, where)
    if given ~= nil and type(given) ~= "table" then
        say("%s has to be a table, there is no welfare until it is", where)
        return nil
    end
    base = type(base) == "table" and base or {}
    given = given or base
    local function take(key)
        if given[key] ~= nil then
            return given[key]
        end
        return base[key]
    end
    local out = { round = take("round"), days = take("days") or 0, levels = {} }
    if not ROUNDS[out.round] then
        say("%s: round has to be \"once\", \"week\" or \"month\", \"once\" is used", where)
        out.round = "once"
    end
    if type(out.days) ~= "number" or not (out.days >= 0) then
        say("%s: days has to be a number, nobody signs until it is", where)
        out.days = NEVER
    end
    local levels = take("levels")
    if levels ~= nil and type(levels) ~= "table" then
        say("%s: levels has to be a list", where)
        levels = nil
    end
    for i, level in ipairs(levels or {}) do
        local spot = ("%s, level %d"):format(where, i)
        local signs = type(level) == "table" and Goods.whole(level.signs, 1)
        local last = out.levels[i - 1]
        --@ The ones after it would come a level too early
        if not signs or last and signs <= last.signs then
            say("%s: signs has to be a whole number higher than the level before, this level and the ones after it are off", spot)
            break
        end
        out.levels[i] = { signs = signs, goods = Goods.store(level.goods, say, spot) }
    end
    return #out.levels > 0 and out or nil
end

--@ The number of the round now, and when it is over. 0 is never
---@return integer round, integer till
function Welfare.round(how, now)
    local day = os.date("*t", now)
    if how == "month" then
        return day.year * 100 + day.month, os.time({ year = day.year, month = day.month + 1, day = 1, hour = 0 })
    end
    if how == "week" then
        local monday = os.date("*t", os.time({ year = day.year, month = day.month, day = day.day - (day.wday + 5) % 7, hour = 12 }))
        return monday.year * 10000 + monday.month * 100 + monday.day, os.time({ year = monday.year, month = monday.month, day = monday.day + 7, hour = 0 })
    end
    return 1, 0
end

--@ Whether this character signed already, in this gang or another one
---@param signed table[]|nil { type, round, till }
---@param kind string|nil Only gangs of this type count, with one gang of each type
function Welfare.signed(signed, kind, round, now)
    for _, entry in ipairs(signed or {}) do
        if (not kind or entry.type == kind) and (entry.round == round or entry.till > now) then
            return true
        end
    end
    return false
end

--@ The levels that open now
---@param level integer The highest one that is open
---@param most integer The highest one the tier reaches
---@return integer[] levels
function Welfare.opens(plan, signs, level, most)
    local out = {}
    for i = level + 1, math.min(most, #plan.levels) do
        if signs < plan.levels[i].signs then
            break
        end
        out[#out + 1] = i
    end
    return out
end

--@ The store has no place for it, so it comes from the config
function Welfare.ammo(plan, name)
    for _, level in ipairs(plan and plan.levels or {}) do
        for _, good in ipairs(level.goods) do
            if good.kind == Goods.WEAPON and good.name == name then
                return good.ammo
            end
        end
    end
    return 0
end

return Welfare
