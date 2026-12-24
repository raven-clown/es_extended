PhoneSecret = {}

--@ Names and tickets nobody can guess. The numbers of math.random can be worked out from a few of them, a hash over them can not

local Secret = PhoneSecret

local K <const> = {}
local START <const> = {}
do
    --@ The first 32 bits of the cube and square roots of the primes, as the standard has them
    local found, n = 0, 2
    while found < 64 do
        local prime = true
        for i = 2, math.floor(n ^ 0.5) do
            if n % i == 0 then
                prime = false
                break
            end
        end
        if prime then
            found = found + 1
            local cube = n ^ (1 / 3)
            K[found] = math.floor((cube - math.floor(cube)) * 2 ^ 32)
            if found <= 8 then
                local square = n ^ 0.5
                START[found] = math.floor((square - math.floor(square)) * 2 ^ 32)
            end
        end
        n = n + 1
    end
end

local MASK <const> = 0xFFFFFFFF

local function turn(x, n)
    return (x >> n | x << (32 - n)) & MASK
end

---@param text string
---@return string hash 64 hexadecimal letters
function Secret.sha256(text)
    local h = { table.unpack(START) }
    local whole = text .. "\128" .. ("\0"):rep((55 - #text) % 64) .. string.pack(">I8", #text * 8)
    for at = 1, #whole, 64 do
        local w = { string.unpack(">I4I4I4I4I4I4I4I4I4I4I4I4I4I4I4I4", whole, at) }
        for i = 17, 64 do
            local a, b = w[i - 15], w[i - 2]
            w[i] = (w[i - 16] + (turn(a, 7) ~ turn(a, 18) ~ a >> 3) + w[i - 7] + (turn(b, 17) ~ turn(b, 19) ~ b >> 10)) & MASK
        end
        local a, b, c, d, e, f, g, last = table.unpack(h)
        for i = 1, 64 do
            local one = last + (turn(e, 6) ~ turn(e, 11) ~ turn(e, 25)) + (e & f ~ ~e & g) + K[i] + w[i]
            local two = (turn(a, 2) ~ turn(a, 13) ~ turn(a, 22)) + (a & b ~ a & c ~ b & c)
            last, g, f, e, d, c, b, a = g, f, e, (d + one) & MASK, c, b, a, (one + two) & MASK
        end
        for i, value in ipairs({ a, b, c, d, e, f, g, last }) do
            h[i] = (h[i] + value) & MASK
        end
    end
    return ("%08x"):rep(8):format(table.unpack(h))
end

local LETTERS <const> = "0123456789abcdefghijklmnopqrstuvwxyz"

--@ The same key as short as it can be: 12 small letters and digits. No capitals, Windows does not tell them apart in a file name
---@param key string At least 16 hexadecimal letters
function Secret.short(key)
    local value, out = tonumber(key:sub(1, 15), 16), {}
    for i = 1, 12 do
        local place = value % 36 + 1
        value = value // 36
        out[i] = LETTERS:sub(place, place)
    end
    return table.concat(out)
end

--@ A maker of keys. seed is anything hard to know from outside, the more the better
---@return fun(): string key 32 hexadecimal letters
function Secret.maker(seed)
    local state, count = Secret.sha256(seed), 0
    return function(more)
        count = count + 1
        local both = Secret.sha256(("%s:%d:%s"):format(state, count, tostring(more)))
        state = Secret.sha256(state .. both)
        return both:sub(1, 32)
    end
end

return Secret
