--@ What in the overview of a player is worth a closer look. Only names and numbers, the page has the words
local Watch = {}
LogWatch = Watch

---@param o { counts: table[], events: table[], hours: table[], peers: table[], same: table[] }
---@param rules table Config.History.Watch
---@return { code: string, n: number, at: number|nil, who: string|nil, char: string|nil, what: string|nil, title: string|nil }[]
function Watch.look(o, rules)
    local out = {}
    if type(rules) ~= "table" then
        return out
    end
    if rules.AntiCheat then
        for _, c in ipairs(o.counts or {}) do
            if c.category == "anticheat" then
                out[#out + 1] = { code = "anticheat", n = c.n, at = c.last }
            end
        end
    end
    if type(rules.Events) == "table" then
        for _, e in ipairs(o.events or {}) do
            out[#out + 1] = { code = "event", n = e.n, at = e.last, what = e.event, title = e.title }
        end
    end
    local hourly = tonumber(rules.MoneyPerHour)
    for _, h in ipairs(hourly and o.hours or {}) do
        if h.got >= hourly then
            out[#out + 1] = { code = "hour", n = h.got, at = h.time }
        end
    end
    local single = tonumber(rules.MoneyFromOne)
    for _, p in ipairs(single and o.peers or {}) do
        if p.kind == "account" and p.got >= single then
            out[#out + 1] = { code = "from", n = p.got, who = p.peer, char = p.char }
        end
    end
    if rules.SameAs and #(o.same or {}) > 0 then
        out[#out + 1] = { code = "same", n = #o.same }
    end
    return out
end

return Watch
