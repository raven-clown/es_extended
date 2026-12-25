GangSign = {}

--@ Names nobody can guess, and the signature of a request to a store that speaks the S3 protocol, so its key never leaves this server

local Sign = GangSign
local BODY <const> = "UNSIGNED-PAYLOAD"
local MASK <const> = 0xFFFFFFFF
local LETTERS <const> = "0123456789abcdefghijklmnopqrstuvwxyz"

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

local function turn(x, n)
    return (x >> n | x << (32 - n)) & MASK
end

---@param text string
---@return string hash 64 hexadecimal letters
function Sign.sha256(text)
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

--@ A maker of keys. seed is anything hard to know from outside, the more the better
---@return fun(more: any): string key 32 hexadecimal letters
function Sign.maker(seed)
    local state, count = Sign.sha256(seed), 0
    return function(more)
        count = count + 1
        local both = Sign.sha256(("%s:%d:%s"):format(state, count, tostring(more)))
        state = Sign.sha256(state .. both)
        return both:sub(1, 32)
    end
end

--@ A key as the name of a file: 12 small letters and digits. No capitals, Windows does not tell them apart
---@param key string At least 16 hexadecimal letters
function Sign.short(key)
    local value, out = tonumber(key:sub(1, 15), 16), {}
    for i = 1, 12 do
        local place = value % 36 + 1
        value = value // 36
        out[i] = LETTERS:sub(place, place)
    end
    return table.concat(out)
end

local function raw(hex)
    return (hex:gsub("%x%x", function(pair)
        return string.char(tonumber(pair, 16))
    end))
end

---@return string hash 32 bytes
function Sign.hmac(key, text)
    if #key > 64 then
        key = raw(Sign.sha256(key))
    end
    key = key .. ("\0"):rep(64 - #key)
    local inner, outer = {}, {}
    for i = 1, 64 do
        local byte = key:byte(i)
        inner[i], outer[i] = string.char(byte ~ 0x36), string.char(byte ~ 0x5c)
    end
    return raw(Sign.sha256(table.concat(outer) .. raw(Sign.sha256(table.concat(inner) .. text))))
end

--@ The parts of an address: "https://store.example.com:9000/some" is the host with its port and what comes before the name of the bucket
---@return string|nil host, string|nil path
function Sign.address(url)
    local host, path = tostring(url or ""):match("^https://([%w%.%-]+:?%d*)(.-)/*$")
    if not host or path:find("[^%w%-%._~/]") then
        return nil
    end
    return host, path
end

local lastFor, lastKey

--@ The key of a day is always the same, only the last one is kept
local function keyOf(r, day)
    local mark = table.concat({ r.secret, day, r.region }, "\n")
    if mark ~= lastFor then
        local key = Sign.hmac("AWS4" .. r.secret, day)
        for _, part in ipairs({ r.region, "s3", "aws4_request" }) do
            key = Sign.hmac(key, part)
        end
        lastFor, lastKey = mark, key
    end
    return lastKey
end

--@ The body is not part of the signature, https keeps it safe on its way
---@param r table { method, host, path, region, key, secret, now = os.time() }
---@return table headers
function Sign.headers(r)
    local time = os.date("!%Y%m%dT%H%M%SZ", r.now)
    local day = time:sub(1, 8)
    local scope = ("%s/%s/s3/aws4_request"):format(day, r.region)
    local signed = "host;x-amz-content-sha256;x-amz-date"
    local request = table.concat({ r.method, r.path, "", "host:" .. r.host, "x-amz-content-sha256:" .. BODY, "x-amz-date:" .. time, "", signed, BODY }, "\n")
    local text = table.concat({ "AWS4-HMAC-SHA256", time, scope, Sign.sha256(request) }, "\n")
    local mark = Sign.hmac(keyOf(r, day), text):gsub(".", function(c)
        return ("%02x"):format(c:byte())
    end)
    return {
        ["x-amz-date"] = time,
        ["x-amz-content-sha256"] = BODY,
        ["Authorization"] = ("AWS4-HMAC-SHA256 Credential=%s/%s, SignedHeaders=%s, Signature=%s"):format(r.key, scope, signed, mark),
    }
end

return Sign
