local Fold = {}
LogFold = Fold

local MAX_NAMES <const> = 50
local SHOWN <const> = 10

function Fold.new()
    return { keys = {} }
end

function Fold.hit(state, key, now, window, limit, entry)
    local k = state.keys[key]
    if not k or now >= k.ends then
        if k and k.folded > 0 then
            state.closed = state.closed or {}
            state.closed[#state.closed + 1] = k
        end
        k = { key = key, ends = now + window, window = window, seen = 0, folded = 0, events = {}, names = 0 }
        state.keys[key] = k
    end
    if k.seen < limit then
        k.seen = k.seen + 1
        return true
    end
    k.folded = k.folded + 1
    k.sample = entry
    if entry and entry.event then
        local name = entry.event
        if not k.events[name] then
            if k.names >= MAX_NAMES then
                name = "other"
            end
            if not k.events[name] then
                k.names = k.names + 1
            end
        end
        k.events[name] = (k.events[name] or 0) + 1
    end
    return false
end

function Fold.due(state, now)
    local out = state.closed or {}
    state.closed = nil
    for key, k in pairs(state.keys) do
        if now >= k.ends then
            state.keys[key] = nil
            if k.folded > 0 then
                out[#out + 1] = k
            end
        end
    end
    return out
end

function Fold.summary(k)
    local names = {}
    for name in pairs(k.events) do
        names[#names + 1] = name
    end
    local more = 0
    if #names > SHOWN then
        table.sort(names, function(a, b)
            if k.events[a] == k.events[b] then
                return a < b
            end
            return k.events[a] > k.events[b]
        end)
        for i = #names, SHOWN + 1, -1 do
            names[i] = nil
            more = more + 1
        end
    end
    table.sort(names)
    local parts = {}
    for i = 1, #names do
        parts[i] = ("%s x%d"):format(names[i], k.events[names[i]])
    end
    local text = table.concat(parts, ", ")
    return more > 0 and ("%s, +%d"):format(text, more) or text
end

return Fold
