PhoneShop = {}

--@ The rules for the shops players set up, and finding the ones near a place without looking at all of them

local Shop = PhoneShop
local EDGE <const> = 20000.0

---@return boolean ok A place in the world and not something a page made up
function Shop.isSpot(x, y, z)
    for _, v in ipairs({ x or false, y or false, z or false }) do
        if type(v) ~= "number" or v ~= v or v < -EDGE or v > EDGE then
            return false
        end
    end
    return true
end

function Shop.far(at, x, y, z)
    local dx, dy, dz = at.x - x, at.y - y, at.z - z
    return math.sqrt(dx * dx + dy * dy + dz * dz)
end

--@ What a player may do. Every line of more that fits only ever gives more
---@param job string|nil
---@param grade integer
---@param group string|nil
---@return integer most, integer[] hours
function Shop.rule(config, job, grade, group)
    local most, seen, hours = config.most, {}, {}
    local function add(list)
        for _, hour in ipairs(list or {}) do
            if not seen[hour] then
                seen[hour], hours[#hours + 1] = true, hour
            end
        end
    end
    add(config.hours)
    for _, line in ipairs(config.more or {}) do
        local fits = line.job ~= nil or line.group ~= nil
        if line.job ~= nil and (line.job ~= job or grade < (line.grade or 0)) then
            fits = false
        end
        if line.group ~= nil and line.group ~= group then
            fits = false
        end
        if fits then
            most = math.max(most, line.most or 0)
            add(line.hours)
        end
    end
    table.sort(hours)
    return most, hours
end

local function whole(value, least)
    return math.type(value) == "integer" and value >= least
end

local function hoursOk(list)
    for _, hour in ipairs(list) do
        if not whole(hour, 1) then
            return false
        end
    end
    return true
end

---@return string|nil wrong What does not work in Config.Shops
function Shop.problem(config)
    if type(config) ~= "table" then
        return "Config.Shops is missing"
    end
    if not whole(config.most, 0) then
        return "Config.Shops.most has to be a whole number"
    end
    if type(config.hours) ~= "table" or #config.hours == 0 or not hoursOk(config.hours) then
        return "Config.Shops.hours needs at least one whole number of hours"
    end
    for _, name in ipairs({ "reach", "see", "pay", "apart" }) do
        if type(config[name]) ~= "number" or config[name] < 0 then
            return ("Config.Shops.%s has to be a number of metres"):format(name)
        end
    end
    if config.see < 1 then
        return "Config.Shops.see has to be at least 1"
    end
    for i, line in ipairs(config.more or {}) do
        if type(line) ~= "table" or line.job == nil and line.group == nil then
            return ("line %d of Config.Shops.more needs a job or a group"):format(i)
        end
        if line.most ~= nil and not whole(line.most, 0) or line.hours ~= nil and (type(line.hours) ~= "table" or not hoursOk(line.hours)) then
            return ("line %d of Config.Shops.more has a most or hours that is no whole number"):format(i)
        end
    end
    for i, zone in ipairs(config.closed or {}) do
        if type(zone) ~= "table" or not Shop.isSpot(zone.x, zone.y, zone.z) or type(zone.radius) ~= "number" then
            return ("line %d of Config.Shops.closed needs x, y, z and radius"):format(i)
        end
    end
end

---@param size number Metres. Nothing further away than this can be asked for
---@return table grid Of things with x, y and z
function Shop.grid(size)
    local self, cells, where = {}, {}, {}

    local function key(x, y)
        return ("%d:%d"):format(math.floor(x / size), math.floor(y / size))
    end

    function self.add(thing)
        self.remove(thing)
        local at = key(thing.x, thing.y)
        cells[at] = cells[at] or {}
        cells[at][thing], where[thing] = true, at
    end

    function self.remove(thing)
        local at = where[thing]
        if at then
            cells[at][thing], where[thing] = nil, nil
            if next(cells[at]) == nil then
                cells[at] = nil
            end
        end
    end

    ---@param most integer|nil
    ---@return table[] list { thing, metres }, the closest one first
    function self.near(at, range, most)
        local out = {}
        for i = -1, 1 do
            for j = -1, 1 do
                for thing in pairs(cells[key(at.x + i * size, at.y + j * size)] or {}) do
                    local far = Shop.far(at, thing.x, thing.y, thing.z)
                    if far <= range then
                        out[#out + 1] = { thing, far }
                    end
                end
            end
        end
        table.sort(out, function(a, b)
            return a[2] < b[2]
        end)
        for i = #out, (most or #out) + 1, -1 do
            out[i] = nil
        end
        return out
    end

    return self
end

return Shop
