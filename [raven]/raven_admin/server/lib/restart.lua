local Restart = {}
AdminRestartMath = Restart

function Restart.parse(times)
    local seen, out = {}, {}
    for _, s in ipairs(times or {}) do
        local h, m = tostring(s):match("^(%d%d?):(%d%d)$")
        h, m = tonumber(h), tonumber(m)
        if h and m and h < 24 and m < 60 then
            local v = h * 60 + m
            if not seen[v] then
                seen[v] = true
                out[#out + 1] = v
            end
        end
    end
    table.sort(out)
    return out
end

function Restart.untilNext(list, t)
    if #list == 0 then
        return nil
    end
    local now = t.hour * 3600 + t.min * 60 + t.sec
    for _, v in ipairs(list) do
        if v * 60 > now then
            return v * 60 - now
        end
    end
    return list[1] * 60 + 86400 - now
end

function Restart.warn(left, marks, done)
    local hit
    for _, m in ipairs(marks) do
        if not done[m] and left <= m * 60 and (not hit or m < hit) then
            hit = m
        end
    end
    if not hit then
        return nil
    end
    for _, m in ipairs(marks) do
        if m >= hit then
            done[m] = true
        end
    end
    return hit
end

return Restart
