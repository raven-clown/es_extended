RavenLook = {}

--@ Which design every part of the screen has. The page keeps the list of what each one looks like

local DESIGNS <const> = { "medal", "float", "rail", "type", "shade", "card" }
local PARTS <const> = { "messages", "items", "announce", "countdown", "prompt", "progress" }

local known, parts <const> = {}, {}
for i = 1, #DESIGNS do
    known[DESIGNS[i]] = true
end
for i = 1, #PARTS do
    parts[PARTS[i]] = true
end

local function quoted(value)
    return type(value) == "string" and ('"%s"'):format(value) or tostring(value)
end

---@param look table? Config.Look
---@return table designs One name for every part
---@return string[] problems What is written wrong in the config, in the words of the file
function RavenLook.designs(look)
    look = type(look) == "table" and look or {}
    local problems = {}

    local function read(value, name, fallback)
        if value == nil then
            return fallback
        end
        if type(value) == "string" and known[value] then
            return value
        end
        problems[#problems + 1] = ("%s is %s, use one of: %s"):format(name, quoted(value), table.concat(DESIGNS, ", "))
        return fallback
    end

    --@ A config from before there was a choice keeps the panels it had
    local all = read(look.design, "Config.Look.design", "card")
    local own = look.designs
    if type(own) ~= "table" then
        if own ~= nil then
            problems[#problems + 1] = ("Config.Look.designs is %s, it has to be a table with a design for each part"):format(quoted(own))
        end
        own = {}
    end
    local out = {}
    for i = 1, #PARTS do
        out[PARTS[i]] = read(own[PARTS[i]], "Config.Look.designs." .. PARTS[i], all)
    end
    for name in pairs(own) do
        if not parts[name] then
            problems[#problems + 1] = ("Config.Look.designs has no part named %s, use: %s"):format(quoted(name), table.concat(PARTS, ", "))
        end
    end
    return out, problems
end

return RavenLook
