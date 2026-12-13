local Feed = {}
AdminFeed = Feed

function Feed.new(max, window)
    return { rows = {}, open = {}, byId = {}, next = 0, max = max, window = window }
end

local function keyOf(e)
    return (e.license or tostring(e.src)) .. "|" .. tostring(e.reason)
end

function Feed.push(f, e, now)
    local key = keyOf(e)
    local row = f.open[key]
    if row and not row.handled and f.byId[row.id] and now - row.time <= f.window then
        row.count = row.count + 1
        row.time = now
        row.detail = e.detail
        row.src = e.src
        return row
    end
    f.next = f.next + 1
    row = {
        id = f.next,
        license = e.license,
        src = e.src,
        name = e.name,
        reason = e.reason,
        detail = e.detail,
        count = 1,
        first = now,
        time = now,
    }
    f.rows[#f.rows + 1] = row
    f.byId[row.id] = row
    f.open[key] = row
    while #f.rows > f.max do
        local old = table.remove(f.rows, 1)
        f.byId[old.id] = nil
        local k = keyOf(old)
        if f.open[k] == old then
            f.open[k] = nil
        end
    end
    return row
end

function Feed.list(f)
    local out = {}
    for i = #f.rows, 1, -1 do
        out[#out + 1] = f.rows[i]
    end
    return out
end

function Feed.handle(f, id, by)
    local row = f.byId[id]
    if not row then
        return false
    end
    row.handled = by
    return true
end

return Feed
