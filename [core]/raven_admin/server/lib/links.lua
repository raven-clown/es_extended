local Links = {}
AdminLinks = Links

local KINDS <const> = { "license2", "steam", "discord", "fivem", "xbl", "live" }

function Links.collect(me, peers, hw, names, withIp)
    local byLicense, list = {}, {}
    local function entry(license, name, last)
        local e = byLicense[license]
        if not e then
            e = { license = license, name = name, last = last or 0, shared = {}, hwid = 0 }
            byLicense[license] = e
            list[#list + 1] = e
        end
        return e
    end
    for _, row in ipairs(peers or {}) do
        if row.license ~= me.license then
            local shared = {}
            for _, kind in ipairs(KINDS) do
                if me[kind] and row[kind] == me[kind] then
                    shared[#shared + 1] = kind
                end
            end
            if withIp and me.ip and row.ip == me.ip then
                shared[#shared + 1] = "ip"
            end
            if #shared > 0 then
                local e = entry(row.license, row.name, row.last_seen)
                for _, k in ipairs(shared) do
                    e.shared[#e.shared + 1] = k
                end
            end
        end
    end
    for _, row in ipairs(hw or {}) do
        if row.license ~= me.license then
            local known = byLicense[row.license]
            local info = names and names[row.license] or {}
            local e = known or entry(row.license, info.name, info.last_seen)
            e.hwid = tonumber(row.n) or 0
            e.shared[#e.shared + 1] = "hwid"
        end
    end
    table.sort(list, function(a, b)
        local wa, wb = #a.shared, #b.shared
        if wa ~= wb then
            return wa > wb
        end
        return (a.last or 0) > (b.last or 0)
    end)
    return list
end

function Links.names(rows)
    local out = { name = {}, char = {} }
    for _, row in ipairs(rows or {}) do
        local bucket = out[row.kind]
        if bucket then
            bucket[#bucket + 1] = { name = row.name, first = row.first_seen, last = row.last_seen }
        end
    end
    for _, bucket in pairs(out) do
        table.sort(bucket, function(a, b) return (a.last or 0) > (b.last or 0) end)
    end
    return out
end

return Links
