local Base64 = {}
LogBase64 = Base64

local ALPHABET <const> = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local V = {}
for i = 1, 64 do
    V[ALPHABET:byte(i)] = i - 1
end
V[45] = 62
V[95] = 63

local byte, char, unpack, concat = string.byte, string.char, table.unpack, table.concat
local FLUSH <const> = 3000

function Base64.payload(uri)
    local start = uri:find(",", 1, true)
    local mime = start and uri:match("^data:([%w/%+%.%-]+)") or nil
    return start and start + 1 or 1, mime
end

function Base64.decode(s, i, j)
    i = i or 1
    j = j or #s
    local out, parts, n = {}, {}, 0
    for p = i, j, 4 do
        local a, b, c, d = byte(s, p, p + 3)
        local x, y = V[a], V[b]
        if not x or not y then
            break
        end
        local bits = x << 18 | y << 12
        out[n + 1] = bits >> 16 & 255
        n = n + 1
        local z = c and V[c]
        if z then
            bits = bits | z << 6
            out[n + 1] = bits >> 8 & 255
            n = n + 1
            local w = d and V[d]
            if w then
                out[n + 1] = (bits | w) & 255
                n = n + 1
            end
        end
        if n >= FLUSH then
            parts[#parts + 1] = char(unpack(out, 1, n))
            n = 0
        end
    end
    if n > 0 then
        parts[#parts + 1] = char(unpack(out, 1, n))
    end
    return concat(parts)
end

return Base64
