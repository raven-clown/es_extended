AgencyFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features = AgencyFeatures

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    window = {}, duty = { "points", "button" }, shifts = {}, idle = {}, gear = {},
    phone = {}, invite = { "near", "id" }, rank = {}, kick = {}, quit = {}, history = {}, bank = {}, pay = { "now", "extras", "rules" },
}

--@ Features that still do something with all of their options off
local ALONE <const> = { pay = true }

--@ Off until somebody turns them on
local OFF <const> = { gear = true, pay = true }

local function has(list, value)
    for _, entry in ipairs(list) do
        if entry == value then
            return true
        end
    end
    return false
end

---@param raw table|nil
---@param say fun(text: string, ...: any)
---@return table<string, table|false>
function Features.read(raw, say)
    local out, broken = {}, raw ~= nil and type(raw) ~= "table"
    if broken then
        say("has to be a table, everything is turned off until it is")
    end
    raw = type(raw) == "table" and raw or {}
    for name in pairs(raw) do
        if not OPTIONS[name] then
            say("does not know %s", tostring(name))
        end
    end
    for name, options in pairs(OPTIONS) do
        local value = raw[name]
        if value == nil then
            value = not broken and not OFF[name]
        elseif type(value) ~= "boolean" and type(value) ~= "table" then
            say("%s has to be true, false or a table, it is turned off", name)
            value = false
        end
        if value == false then
            out[name] = false
        else
            local given, entry = type(value) == "table" and value or {}, {}
            for option in pairs(given) do
                if not has(options, option) then
                    say("%s does not know %s", name, tostring(option))
                end
            end
            local any = #options == 0 or ALONE[name] == true
            for _, option in ipairs(options) do
                local one = given[option]
                if one ~= nil and type(one) ~= "boolean" then
                    say("%s.%s has to be true or false, it is turned off", name, option)
                    one = false
                end
                entry[option] = one ~= false
                any = any or entry[option]
            end
            --@ Without any of its options there is nothing left of it
            out[name] = any and entry
        end
    end
    --@ Time that nobody writes down can not stop counting
    out.idle = out.shifts and out.idle
    return out
end

return Features
