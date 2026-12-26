PoliceFeatures = {}

--@ The switches of Config.Features. Each one is false or a table with its options, so whoever asks needs no second check

local Features = PoliceFeatures

--@ What a feature has when the config says only true
local OPTIONS <const> = {
    menu = {},
    card = { "job", "group", "logo", "photo" },
    cuff = { "key", "rejoin" },
    escort = {}, vehicle = {}, search = {}, owner = {}, impound = {}, agency = {}, match = {},
    board = { "cards", "officers", "merge", "latest" },
    history = {},
    charge = { "change", "case" },
    jail = { "card", "clothes", "revive", "announce" },
    records = {},
    wanted = { "watch", "badge" },
    curfew = { "map", "edge", "warn" },
    chase = {},
}

--@ These are still something when all of their options are off
local BARE <const> = { card = true, cuff = true, board = true, charge = true, jail = true, wanted = true, curfew = true }
--@ Options that have to be asked for
local QUIET <const> = { ["jail.announce"] = true }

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
            value = not broken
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
            local any = #options == 0 or BARE[name] == true
            for _, option in ipairs(options) do
                local one = given[option]
                if one ~= nil and type(one) ~= "boolean" then
                    say("%s.%s has to be true or false, it is turned off", name, option)
                    one = false
                end
                if one == nil then
                    one = not QUIET[name .. "." .. option]
                end
                entry[option] = one
                any = any or entry[option]
            end
            out[name] = any and entry
        end
    end
    return out
end

return Features
