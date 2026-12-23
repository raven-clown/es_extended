--@ What a log is about, as "kind:name": raven_vault:personal:char1:abc, plate:ABC 123, job:police
--@ Item records carry the same names in their place, so one name finds both
local Links = {}
LogLinks = Links

local MOST <const> = 20
local LONGEST <const> = 64
local TRUNK <const> = "raven_trunk:"
local PLATE <const> = "plate:"

function Links.one(value)
    if type(value) ~= "string" then
        return nil
    end
    local kind, name = value:gsub("%c+", " "):match("^%s*([%w_%-]+):%s*(.-)%s*$")
    if not kind or name == "" then
        return nil
    end
    return LogText.cut(kind:lower() .. ":" .. name, LONGEST)
end

---@param value string|string[]|nil
---@return string[]|nil
function Links.clean(value)
    if type(value) == "string" then
        value = { value }
    end
    if type(value) ~= "table" then
        return nil
    end
    local out, seen = {}, {}
    for i = 1, math.min(#value, 32) do
        local ref = Links.one(value[i])
        if ref and not seen[ref] and #out < MOST then
            seen[ref] = true
            out[#out + 1] = ref
        end
    end
    return #out > 0 and out or nil
end

---A plate and its trunk belong together
---@return string[] names, string|nil plate
function Links.related(ref)
    ref = Links.one(ref)
    if not ref then
        return {}
    end
    if ref:sub(1, #PLATE) == PLATE then
        local plate = ref:sub(#PLATE + 1):upper()
        return { PLATE .. plate, TRUNK .. plate }, plate
    end
    if ref:sub(1, #TRUNK) == TRUNK then
        local plate = ref:sub(#TRUNK + 1):upper()
        return { TRUNK .. plate, PLATE .. plate }, plate
    end
    return { ref }
end

return Links
