local Tools = {}
AdminTools = Tools

local CHECKS <const> = {
    noclip = { "movement", "abilities" },
    god = { "godmode" },
    invisible = { "invisible" },
    superjump = { "abilities" },
    fastrun = { "movement" },
    fastswim = { "movement" },
    stamina = {},
    names = {},
    spectate = { "movement", "abilities", "invisible" },
}

Tools.LIST = { "noclip", "god", "invisible", "superjump", "fastrun", "fastswim", "stamina", "names" }

local SELF = {}
for _, name in ipairs(Tools.LIST) do
    SELF[name] = true
end

function Tools.valid(name)
    return SELF[name] == true
end

local function set(active)
    local out = {}
    for name, on in pairs(active or {}) do
        if on and CHECKS[name] then
            for _, c in ipairs(CHECKS[name]) do
                out[c] = true
            end
        end
    end
    return out
end

local function sorted(map)
    local out = {}
    for k in pairs(map) do
        out[#out + 1] = k
    end
    table.sort(out)
    return out
end

function Tools.checks(active)
    return sorted(set(active))
end

function Tools.extra(active, name)
    local have = set(active)
    local out = {}
    for _, c in ipairs(CHECKS[name] or {}) do
        if not have[c] then
            out[#out + 1] = c
        end
    end
    table.sort(out)
    return out
end

function Tools.diff(before, after)
    local a, b = set(before), set(after)
    local add, clear = {}, {}
    for k in pairs(b) do
        if not a[k] then
            add[k] = true
        end
    end
    for k in pairs(a) do
        if not b[k] then
            clear[k] = true
        end
    end
    return { set = sorted(add), clear = sorted(clear) }
end

return Tools
