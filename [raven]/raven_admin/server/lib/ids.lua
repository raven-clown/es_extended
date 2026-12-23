local Ids = {}
AdminIds = Ids

local STRONG <const> = { "license", "license2", "steam", "discord", "fivem", "xbl", "live" }
local IS_STRONG = {}
for _, k in ipairs(STRONG) do
    IS_STRONG[k] = true
end

Ids.STRONG = STRONG
Ids.IS_STRONG = IS_STRONG

function Ids.parse(list)
    local out = {}
    for _, id in ipairs(list or {}) do
        if type(id) == "string" then
            local kind = id:match("^(%w+):.+$")
            if kind and (IS_STRONG[kind] or kind == "ip") and not out[kind] then
                out[kind] = id
            end
        end
    end
    return out
end

function Ids.values(ids, tokens, opts)
    local out = {}
    for _, kind in ipairs(STRONG) do
        if ids[kind] then
            out[#out + 1] = { kind, ids[kind] }
        end
    end
    if opts.BanIp and ids.ip then
        out[#out + 1] = { "ip", ids.ip }
    end
    local seen = {}
    for _, t in ipairs(tokens or {}) do
        if type(t) == "string" and t ~= "" and not seen[t] then
            seen[t] = true
            out[#out + 1] = { "token", "token:" .. t }
        end
    end
    return out
end

--@ Every ban that matches enough, the best match first and the oldest of two equal ones first: { { id, link }, ... }
function Ids.matches(rows, opts)
    local need = math.max(1, math.floor(tonumber(opts.TokenMatch) or 2))
    local bans = {}
    for _, row in ipairs(rows or {}) do
        local id = tonumber(row.ban_id)
        if id then
            local b = bans[id]
            if not b then
                b = { strong = 0, token = 0, ip = 0, seen = {} }
                bans[id] = b
            end
            if not b.seen[row.value] then
                b.seen[row.value] = true
                if IS_STRONG[row.kind] then
                    b.strong = b.strong + 1
                elseif row.kind == "token" then
                    b.token = b.token + 1
                elseif row.kind == "ip" then
                    b.ip = b.ip + 1
                end
            end
        end
    end
    local out = {}
    for id, b in pairs(bans) do
        if b.strong > 0 or b.token >= need or (opts.BanIp and b.ip > 0) then
            local score = b.strong * 1000 + (b.token >= need and b.token or 0) * 10 + b.ip
            out[#out + 1] = { id = id, link = b.strong > 0, score = score }
        end
    end
    table.sort(out, function(a, b)
        if a.score ~= b.score then
            return a.score > b.score
        end
        return a.id < b.id
    end)
    return out
end

function Ids.decide(rows, opts)
    local first = Ids.matches(rows, opts)[1]
    if first then
        return first.id, first.link
    end
end

function Ids.missing(have, values)
    local out = {}
    for _, v in ipairs(values) do
        if not have[v[2]] then
            out[#out + 1] = v
        end
    end
    return out
end

return Ids
