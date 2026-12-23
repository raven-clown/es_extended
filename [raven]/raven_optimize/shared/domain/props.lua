OptimizeProps = {}

local Props = OptimizeProps

--@ A prop travels as a number (its place in the list of names) or as eight whole numbers: model, bone, position in
--@ millimeters and rotation in tenths of a degree
local FIELDS <const> = 8

local function finite(value)
    value = tonumber(value)
    return value and value == value and value > -1e6 and value < 1e6 and value or nil
end

local function axes(value)
    local kind = type(value)
    if value == nil then
        return 0.0, 0.0, 0.0
    end
    if kind ~= "table" and kind ~= "vector3" and kind ~= "userdata" then
        return nil
    end
    local x, y, z = finite(value.x), finite(value.y), finite(value.z)
    if x and y and z then
        return x, y, z
    end
end

local function outside(value, least, most)
    return value < least or value > most
end

local function whole(value)
    return math.floor(value + 0.5)
end

---@param options table { named, models, most, offset, hash = function(name) }
function Props.new(options)
    local self = { problems = {}, named = 0 }
    local names, places, models = {}, {}, {}
    local most, offset = options.most, options.offset * 1000

    local function hash(model)
        if type(model) == "string" and model ~= "" then
            model = options.hash(model)
        end
        return math.type(model) == "integer" and model & 0xFFFFFFFF or nil
    end

    local function read(raw)
        if type(raw) ~= "table" then
            return nil
        end
        local model, bone = hash(raw.model), math.tointeger(tonumber(raw.bone) or 0)
        local x, y, z = axes(raw.pos)
        local rx, ry, rz = axes(raw.rot)
        if model and bone and bone >= 0 and bone <= 65535 and x and rx then
            return { model, bone, whole(x * 1000), whole(y * 1000), whole(z * 1000),
                whole(rx % 360 * 10), whole(ry % 360 * 10), whole(rz % 360 * 10) }
        end
    end

    local function opened(key, packed, v)
        return {
            key = key, packed = packed, model = v[1], bone = v[2],
            x = v[3] / 1000, y = v[4] / 1000, z = v[5] / 1000,
            rx = v[6] / 10, ry = v[7] / 10, rz = v[8] / 10,
        }
    end

    for name in pairs(options.named) do
        names[#names + 1] = tostring(name)
    end
    table.sort(names)
    local known = {}
    for _, name in ipairs(names) do
        local values = read(options.named[name])
        if values then
            known[#known + 1] = values
            places[name] = #known
            models[values[1]] = true
        else
            self.problems[#self.problems + 1] = name
        end
    end
    self.named = #known
    for _, model in ipairs(options.models) do
        local value = hash(model)
        if value then
            models[value] = true
        end
    end

    ---@param what string|table a name, or { model, bone, pos, rot }
    ---@return any packed, string? why "unknown", "wrong", "model" or "offset"
    function self.pack(what)
        if type(what) == "string" then
            return places[what], not places[what] and "unknown" or nil
        end
        local values = read(what)
        if not values then
            return nil, "wrong"
        end
        if not models[values[1]] then
            return nil, "model"
        end
        for i = 3, 5 do
            if outside(values[i], -offset, offset) then
                return nil, "offset"
            end
        end
        return values
    end

    ---@return table? prop { key, packed, model, bone, x, y, z, rx, ry, rz }, nil when it is not allowed
    function self.open(packed)
        if math.type(packed) == "integer" then
            return known[packed] and opened(("%d"):format(packed), packed, known[packed])
        end
        if type(packed) ~= "table" then
            return nil
        end
        local values = {}
        for i = 1, FIELDS do
            local value = packed[i]
            if math.type(value) ~= "integer" then
                return nil
            end
            values[i] = value
        end
        if not models[values[1]] or values[2] < 0 or values[2] > 65535 then
            return nil
        end
        for i = 3, 5 do
            if outside(values[i], -offset, offset) then
                return nil
            end
        end
        for i = 6, 8 do
            if outside(values[i], 0, 3600) then
                return nil
            end
        end
        return opened(table.concat(values, ","), values, values)
    end

    ---@return table list the props that are allowed, each one once
    ---@return boolean clean false when something was left out
    function self.list(value)
        local out, seen = {}, {}
        if type(value) ~= "table" then
            return out, false
        end
        local clean = #value <= most
        for i = 1, math.min(#value, most) do
            local prop = self.open(value[i])
            if not prop then
                clean = false
            elseif not seen[prop.key] then
                seen[prop.key] = true
                out[#out + 1] = prop
            end
        end
        return out, clean
    end

    return self
end

--@ The props of one player by the slot a script gave them, in the order they were put on
---@return table slots
function Props.slots(most)
    local self, list = {}, {}

    local function find(key)
        for i = 1, #list do
            if list[i].key == key then
                return i
            end
        end
    end

    ---@return boolean ok false when all slots are taken
    function self.set(owner, slot, packed)
        local key = ("%s:%s"):format(owner, tostring(slot))
        local i = find(key)
        if not i and #list >= most then
            return false
        end
        list[i or #list + 1] = { key = key, owner = owner, packed = packed }
        return true
    end

    ---@return boolean changed
    function self.clear(owner, slot)
        local i = find(("%s:%s"):format(owner, tostring(slot)))
        if i then
            table.remove(list, i)
        end
        return i ~= nil
    end

    ---@return boolean changed
    function self.drop(owner)
        local before = #list
        for i = before, 1, -1 do
            if list[i].owner == owner then
                table.remove(list, i)
            end
        end
        return #list ~= before
    end

    function self.packed()
        local out = {}
        for i = 1, #list do
            out[i] = list[i].packed
        end
        return out
    end

    return self
end

return Props
