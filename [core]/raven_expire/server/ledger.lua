local Ledger = {}
ExpireLedger = Ledger

local function copy(batches)
    local out = {}
    for i = 1, #batches do
        local b = batches[i]
        out[i] = { id = b.id, count = b.count, expires = b.expires }
    end
    return out
end

local function sort(batches)
    table.sort(batches, function(a, b)
        if a.expires ~= b.expires then
            return a.expires < b.expires
        end
        return (a.id or math.maxinteger) < (b.id or math.maxinteger)
    end)
    return batches
end

function Ledger.total(batches)
    local n = 0
    for i = 1, #batches do
        n = n + batches[i].count
    end
    return n
end

function Ledger.soonest(batches)
    local best
    for i = 1, #batches do
        local e = batches[i].expires
        if not best or e < best then
            best = e
        end
    end
    return best
end

function Ledger.grant(batches, mode, count, seconds, now)
    local out = copy(batches)
    if mode == "pass" then
        local b = out[1]
        if b then
            b.count = 1
            b.expires = math.max(b.expires, now) + seconds
            for i = #out, 2, -1 do
                out[i] = nil
            end
            return out, 0
        end
        out[1] = { count = 1, expires = now + seconds }
        return out, 1
    end
    out[#out + 1] = { count = count, expires = now + seconds }
    return sort(out), count
end

function Ledger.tracked(items, weapons, kind, name)
    if kind == "weapon" then
        return weapons[name] == true
    end
    return items[name] ~= nil
end

function Ledger.trim(batches, have)
    if have == nil then
        return batches, false
    end
    local extra = Ledger.total(batches) - math.max(0, have)
    if extra <= 0 then
        return batches, false
    end
    local out = sort(copy(batches))
    local keep = {}
    for i = 1, #out do
        local b = out[i]
        if extra > 0 then
            local cut = math.min(extra, b.count)
            b.count = b.count - cut
            extra = extra - cut
        end
        if b.count > 0 then
            keep[#keep + 1] = b
        end
    end
    return keep, true
end

function Ledger.due(batches, now)
    local n, keep = 0, {}
    for i = 1, #batches do
        local b = batches[i]
        if b.expires <= now then
            n = n + b.count
        else
            keep[#keep + 1] = { id = b.id, count = b.count, expires = b.expires }
        end
    end
    return n, keep
end

return Ledger
