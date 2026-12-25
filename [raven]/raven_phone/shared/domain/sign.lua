PhoneSign = {}

--@ Signs a request to a store that speaks the S3 protocol, so the key itself never leaves this server

local Sign, Secret = PhoneSign, PhoneSecret
local BODY <const> = "UNSIGNED-PAYLOAD"

local function raw(hex)
    return (hex:gsub("%x%x", function(pair)
        return string.char(tonumber(pair, 16))
    end))
end

---@return string hash 32 bytes
function Sign.hmac(key, text)
    if #key > 64 then
        key = raw(Secret.sha256(key))
    end
    key = key .. ("\0"):rep(64 - #key)
    local inner, outer = {}, {}
    for i = 1, 64 do
        local byte = key:byte(i)
        inner[i], outer[i] = string.char(byte ~ 0x36), string.char(byte ~ 0x5c)
    end
    return raw(Secret.sha256(table.concat(outer) .. raw(Secret.sha256(table.concat(inner) .. text))))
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

--@ The body is not part of the signature, https keeps it safe on its way. A hash over megabytes would hold up the server
---@param r table { method, host, path, region, key, secret, now = os.time() }
---@return table headers
function Sign.headers(r)
    local time = os.date("!%Y%m%dT%H%M%SZ", r.now)
    local day = time:sub(1, 8)
    local scope = ("%s/%s/s3/aws4_request"):format(day, r.region)
    local signed = "host;x-amz-content-sha256;x-amz-date"
    local request = table.concat({ r.method, r.path, "", "host:" .. r.host, "x-amz-content-sha256:" .. BODY, "x-amz-date:" .. time, "", signed, BODY }, "\n")
    local text = table.concat({ "AWS4-HMAC-SHA256", time, scope, Secret.sha256(request) }, "\n")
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
