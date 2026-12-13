local Reports = {}
AdminReportRules = Reports

function Reports.new()
    return { last = {} }
end

function Reports.cut(s, max)
    if not utf8.len(s) then
        s = s:gsub("[\128-\255]", "")
    end
    local stop = utf8.offset(s, max + 1)
    if stop then
        s = s:sub(1, stop - 1)
    end
    return s
end

function Reports.check(state, license, now, text, open, cfg)
    if type(text) ~= "string" then
        return nil, "short"
    end
    text = text:gsub("[%c]+", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
    text = Reports.cut(text, cfg.MaxLength or 300)
    if (utf8.len(text) or #text) < (cfg.MinLength or 5) then
        return nil, "short"
    end
    local last = state.last[license]
    local wait = cfg.Cooldown or 60
    if last and now - last < wait then
        return nil, "cooldown", wait - (now - last)
    end
    if open and open >= (cfg.MaxOpen or 3) then
        return nil, "open"
    end
    return text
end

function Reports.sent(state, license, now)
    state.last[license] = now
end

function Reports.hold(state, license, now)
    local prev = state.last[license]
    state.last[license] = now
    return prev
end

function Reports.undo(state, license, prev)
    state.last[license] = prev
end

return Reports
