local Text = {}
LogText = Text

local function clean(s)
    if utf8.len(s) then
        return s
    end
    local out, i = {}, 1
    while i <= #s do
        local ok, bad = utf8.len(s, i)
        if ok then
            out[#out + 1] = s:sub(i)
            break
        end
        out[#out + 1] = s:sub(i, bad - 1) .. "?"
        i = bad + 1
    end
    return table.concat(out)
end

---Cuts to n characters, never inside one, and replaces bytes that are not UTF-8.
function Text.cut(value, n)
    local s = clean(tostring(value))
    if utf8.len(s) > n then
        s = s:sub(1, utf8.offset(s, n + 1) - 1)
    end
    return s
end

return Text
