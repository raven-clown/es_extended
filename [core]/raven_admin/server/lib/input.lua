local Input = {}
AdminInput = Input

local function whole(v)
    v = tonumber(v)
    if not v or v ~= v or v == math.huge or v == -math.huge or v % 1 ~= 0 then
        return nil
    end
    return math.tointeger(v)
end

function Input.text(v, min, max)
    if type(v) ~= "string" then
        return nil
    end
    local s = v:gsub("[%c]+", " "):gsub("%s+", " "):match("^%s*(.-)%s*$")
    local n = utf8.len(s)
    if not n then
        s = s:gsub("[\128-\255]", "")
        n = #s
    end
    if n > max then
        s = s:sub(1, utf8.offset(s, max + 1) - 1)
        n = max
    end
    if n < min then
        return nil
    end
    return s
end

function Input.count(v, max)
    local n = whole(v)
    if not n or n < 1 or n > max then
        return nil
    end
    return n
end

function Input.money(v, max)
    local n = whole(v)
    if not n or n < 0 or n > max then
        return nil
    end
    return n
end

function Input.license(v)
    if type(v) ~= "string" or #v > 64 or not v:match("^license:[%da-f]+$") then
        return nil
    end
    return v
end

function Input.duration(hours, maxDays, permanent)
    if hours == nil or hours == 0 then
        if not permanent then
            return nil, "permanent"
        end
        return nil
    end
    local h = whole(hours)
    if not h or h < 1 then
        return nil, "bad"
    end
    if h > maxDays * 24 and not permanent then
        return nil, "too_long"
    end
    return h * 3600
end

function Input.balance(mode, current, amount, max)
    local value
    if mode == "add" then
        value = current + amount
    elseif mode == "remove" then
        value = math.max(math.min(current, 0), current - amount)
    elseif mode == "set" then
        value = amount
    else
        return nil
    end
    if value > max then
        return nil
    end
    return value
end

return Input
