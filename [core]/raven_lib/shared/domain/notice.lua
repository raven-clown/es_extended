RavenNotice = {}

--@ Messages from the server travel as one number instead of a sentence. Both sides read the same locale file,
--@ so the server sends the place of a text in it and the client looks the text up

local KINDS <const> = { info = 0, success = 1, error = 2 }
local NAMES <const> = { [0] = "info", "success", "error" }

--@ Plain byte order. The < operator follows the language of the machine, which can differ between server and player
local function before(a, b)
    for i = 1, math.min(#a, #b) do
        local x, y = a:byte(i), b:byte(i)
        if x ~= y then
            return x < y
        end
    end
    return #a < #b
end

---@param texts table<string, string> A locale table, the same on server and client. Other values in it are skipped
---@param show? fun(value: any): any Client: turns a sent value into what the player reads, for example an item name into its label
---@return table
function RavenNotice.new(texts, show)
    local keys, ids = {}, {}
    for key, text in pairs(texts) do
        if type(key) == "string" and type(text) == "string" then
            keys[#keys + 1] = key
        end
    end
    table.sort(keys, before)
    for i = 1, #keys do
        ids[keys[i]] = i
    end

    local self = {}

    --@ Server: what to send for a locale key. Text that is not a key, for example from a hook, is sent as it is
    ---@param key string
    ---@param kind? string "info", "success" or "error"
    ---@param ... any Values for the %s and %d of the text
    function self.pack(key, kind, ...)
        local id = ids[key]
        if not id then
            return key, KINDS[kind] or 0
        end
        return id * 4 + (KINDS[kind] or 0), ...
    end

    --@ Client: the text and kind of what pack returned, and the locale key it came from
    ---@param value integer | string
    ---@return string? text, string kind, string? key
    function self.read(value, ...)
        if type(value) ~= "number" then
            return value, NAMES[...] or "info"
        end
        local key = keys[value // 4]
        local text = texts[key]
        if text and select("#", ...) > 0 then
            local values = table.pack(...)
            if show then
                for i = 1, values.n do
                    values[i] = show(values[i])
                end
            end
            local ok, filled = pcall(string.format, text, table.unpack(values, 1, values.n))
            text = ok and filled or text
        end
        return text, NAMES[value % 4] or "info", key
    end

    --@ A locale key as a number and back, for answers that carry a reason without being shown right away
    function self.id(key)
        return ids[key]
    end

    function self.key(id)
        return keys[id]
    end

    return self
end

return RavenNotice
