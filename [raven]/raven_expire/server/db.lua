ExpireDB = {}

local ready = false

Config.DatabaseReady(function()
    Config.DatabaseCreate()
    ready = true
end)

function ExpireDB.ready()
    return ready
end

function ExpireDB.load(identifier)
    local rows = Config.DatabaseLoad(identifier)
    local out = { item = {}, weapon = {} }
    for i = 1, #rows do
        local r = rows[i]
        local set = out[r.kind]
        if set then
            local name = r.kind == "weapon" and string.upper(r.name) or r.name
            set[name] = set[name] or {}
            local list = set[name]
            list[#list + 1] = { id = r.id, count = r.count, expires = r.expires_at }
        end
    end
    for _, set in pairs(out) do
        for _, list in pairs(set) do
            table.sort(list, function(a, b) return a.expires < b.expires end)
        end
    end
    return out
end

local function byId(list)
    local map = {}
    for i = 1, #list do
        if list[i].id then
            map[list[i].id] = list[i]
        end
    end
    return map
end

function ExpireDB.sync(identifier, kind, name, before, after)
    local old, now = byId(before), os.time()
    local seen = {}
    for i = 1, #after do
        local b = after[i]
        if b.id then
            seen[b.id] = true
            local o = old[b.id]
            if not o or o.count ~= b.count or o.expires ~= b.expires then
                Config.DatabaseUpdate(b.id, b.count, b.expires)
            end
        else
            b.id = Config.DatabaseAdd(identifier, kind, name, b.count, b.expires, now)
        end
    end
    local gone = {}
    for id in pairs(old) do
        if not seen[id] then
            gone[#gone + 1] = id
        end
    end
    if #gone > 0 then
        Config.DatabaseDelete(gone)
    end
end
