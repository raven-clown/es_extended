EconomyUsage = {}

local Period = EconomyPeriod

local function hash(s)
    local h = 2166136261
    for i = 1, #s do
        h = ((h ~ s:byte(i)) * 16777619) & 0xffffffff
    end
    return ("%08x"):format(h)
end

--@ SQL key of one offer, short enough for the primary key
function EconomyUsage.scope(shopId, offerId)
    local s = shopId .. "/" .. offerId
    if #s <= 96 then
        return s
    end
    return shopId:sub(1, 40) .. "/" .. offerId:sub(1, 40) .. "#" .. hash(s)
end

function EconomyUsage.used(rows, scope, period)
    local r = rows and rows[scope]
    return (r and r.p == period) and r.n + (r.held or 0) or 0
end

--@ Total used in a period as it should be stored, nil once the row is gone or has moved on
function EconomyUsage.current(rows, scope, period)
    local r = rows and rows[scope]
    if r and r.p == period then
        return r.n
    end
    return nil
end

function EconomyUsage.add(rows, scope, period, n)
    local r = rows[scope]
    if r and r.p == period then
        r.n = r.n + n
    else
        r = { p = period, n = n }
        rows[scope] = r
    end
    return r.n
end

--@ A trade that waits for something holds its times, so nobody else gets them meanwhile. They are not saved
function EconomyUsage.hold(rows, scope, period, n)
    EconomyUsage.add(rows, scope, period, 0)
    rows[scope].held = (rows[scope].held or 0) + n
end

---@param done boolean|nil The trade went through, so they are used now
function EconomyUsage.letGo(rows, scope, period, n, done)
    local r = rows[scope]
    if r and r.p == period and r.held then
        r.held = r.held > n and r.held - n or nil
    end
    if done and (not r or r.p == period) then
        EconomyUsage.add(rows, scope, period, n)
    end
end

--@ What is left of an offer for one player in the current period
function EconomyUsage.status(offer, scope, playerRows, globalRows, now, offset)
    local period = Period.key(offer.reset, now, offer.resetAt, offset)
    local s = { period = period }
    if offer.limit then
        s.left = math.max(0, offer.limit - EconomyUsage.used(playerRows, scope, period))
    end
    if offer.stock then
        s.stock = math.max(0, offer.stock - EconomyUsage.used(globalRows, scope, period))
    end
    if offer.limit or offer.stock then
        s.reset = Period.nextReset(offer.reset, now, offer.resetAt, offset)
    end
    return s
end

function EconomyUsage.allowed(status, times)
    if status.left and times > status.left then
        return false, status.left == 0 and "done" or "limit"
    end
    if status.stock and times > status.stock then
        return false, status.stock == 0 and "sold_out" or "stock"
    end
    return true
end

--@ Rows read from SQL into the in-memory shape
function EconomyUsage.fromRows(list)
    local rows = {}
    for i = 1, #(list or {}) do
        local r = list[i]
        if type(r.scope) == "string" and type(r.period) == "string" then
            rows[r.scope] = { p = r.period, n = tonumber(r.used) or 0 }
        end
    end
    return rows
end

return EconomyUsage
