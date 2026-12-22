NameLayers = {}

--@ Several scripts can change the label of one player. Each has a layer of its own, the newest one counts for every field,
--@ and a player stays hidden until nobody hides them any more

local FIELDS <const> = { name = 48, tag = 24, color = 16 }

local function cut(value, most)
    if type(value) ~= "string" or value == "" then
        return nil
    end
    local last = utf8.len(value) and utf8.offset(value, most + 1)
    if last then
        return value:sub(1, last - 1)
    end
    return utf8.len(value) and value or nil
end

--@ The state of a player, without anything the server does not write
---@return table { n, t, c, h }
function NameLayers.clean(value)
    if type(value) ~= "table" then
        return {}
    end
    return {
        n = cut(value.n, FIELDS.name),
        t = cut(value.t, FIELDS.tag),
        c = cut(value.c, FIELDS.color),
        h = value.h == true or nil,
    }
end

---@return boolean
function NameLayers.same(value, wanted)
    wanted = wanted or {}
    if value ~= nil and type(value) ~= "table" then
        return false
    end
    for key, entry in pairs(value or {}) do
        if wanted[key] ~= entry then
            return false
        end
    end
    for key, entry in pairs(wanted) do
        if not value or value[key] ~= entry then
            return false
        end
    end
    return true
end

function NameLayers.new()
    local self = {}
    local layers = {}
    local serial = 0

    --@ What the clients need to know, short keys because everyone gets it. nil when nothing is set
    local function merged(playerId)
        local list = {}
        for _, layer in pairs(layers[playerId] or {}) do
            list[#list + 1] = layer
        end
        table.sort(list, function(a, b)
            return a.serial < b.serial
        end)
        local out = {}
        for i = 1, #list do
            out.n = list[i].name or out.n
            out.t = list[i].tag or out.t
            out.c = list[i].color or out.c
            out.h = list[i].hidden or out.h
        end
        return next(out) and out or nil
    end

    --@ options = { name, tag, color, hidden }. A field that is false takes it back, one that is missing stays
    ---@return table? merged
    function self.set(playerId, owner, options)
        local mine = layers[playerId] or {}
        local layer = mine[owner] or {}
        for field, most in pairs(FIELDS) do
            if options[field] ~= nil then
                layer[field] = cut(options[field], most)
            end
        end
        if options.hidden ~= nil then
            layer.hidden = options.hidden == true or nil
        end
        layer.serial = nil
        serial = serial + 1
        if next(layer) then
            layer.serial = serial
            mine[owner] = layer
        else
            mine[owner] = nil
        end
        layers[playerId] = next(mine) and mine or nil
        return merged(playerId)
    end

    function self.clear(playerId, owner)
        local mine = layers[playerId]
        if mine then
            mine[owner] = nil
            layers[playerId] = next(mine) and mine or nil
        end
        return merged(playerId)
    end

    function self.hidden(playerId, owner)
        local layer = (layers[playerId] or {})[owner]
        return layer ~= nil and layer.hidden == true
    end

    function self.drop(playerId)
        layers[playerId] = nil
    end

    --@ The players a script changed, for when it stops
    ---@return integer[]
    function self.players(owner)
        local out = {}
        for playerId, mine in pairs(layers) do
            if mine[owner] then
                out[#out + 1] = playerId
            end
        end
        table.sort(out)
        return out
    end

    self.read = merged
    return self
end

return NameLayers
