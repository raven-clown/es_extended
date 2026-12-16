local Base64 = {}
AdminBase64 = Base64

local ALPHABET <const> = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local A = {}
for i = 1, 64 do
    A[i - 1] = ALPHABET:sub(i, i)
end

local byte, concat = string.byte, table.concat

function Base64.encode(s)
    local out, n = {}, 0
    local len = #s
    for i = 1, len - 2, 3 do
        local a, b, c = byte(s, i, i + 2)
        local v = a << 16 | b << 8 | c
        n = n + 1
        out[n] = A[v >> 18] .. A[v >> 12 & 63] .. A[v >> 6 & 63] .. A[v & 63]
    end
    local rest = len % 3
    if rest == 1 then
        local v = byte(s, len) << 16
        n = n + 1
        out[n] = A[v >> 18] .. A[v >> 12 & 63] .. "=="
    elseif rest == 2 then
        local a, b = byte(s, len - 1, len)
        local v = a << 16 | b << 8
        n = n + 1
        out[n] = A[v >> 18] .. A[v >> 12 & 63] .. A[v >> 6 & 63] .. "="
    end
    return concat(out)
end

return Base64
