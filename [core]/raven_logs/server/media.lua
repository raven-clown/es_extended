Media = {}

local RESOURCE <const> = GetCurrentResourceName()
local DIR <const> = GetResourcePath(RESOURCE) .. "/media/"
local CHUNK <const> = 8192
local EXT <const> = { jpg = "image/jpeg", webp = "image/webp", png = "image/png", webm = "video/webm" }
local imageCooldown, videoCooldown = {}, {}

Media.TYPES = EXT

function Media.provider()
    if GetResourceState("screencapture") == "started" then
        return "screencapture"
    end
    if GetResourceState("screenshot-basic") == "started" then
        return "screenshot-basic"
    end
    return nil
end

local function osEntropy()
    for _, path in ipairs({ "/dev/urandom" }) do
        local ok, file = pcall(io.open, path, "rb")
        if ok and file then
            local bytes = file:read(32)
            file:close()
            if bytes and #bytes == 32 then
                return bytes
            end
        end
    end
    return ""
end

local secret = LogSha256.digest(table.concat({
    GetConvar("raven_logs_token", ""),
    osEntropy(),
    tostring(os.time()),
    tostring(os.clock()),
    tostring(GetGameTimer()),
    tostring({}),
    tostring(math.random(0, 0x7fffffff)),
    GetResourcePath(RESOURCE),
}, "|"))
local counter = 0

local function newName(ext)
    counter = counter + 1
    return LogSha256.hmac(secret, ("%d|%d|%d|%s"):format(counter, os.time(), GetGameTimer(), tostring(math.random(0, 0x7fffffff)))):sub(1, 32) .. "." .. ext
end

function Media.valid(name)
    if type(name) ~= "string" then
        return nil
    end
    local ext = name:match("^%x+%.(%a+)$")
    return ext and EXT[ext] or nil
end

function Media.read(name)
    local mime = Media.valid(name)
    if not mime or not io or not io.open then
        return nil
    end
    local file = io.open(DIR .. name, "rb")
    if not file then
        return nil
    end
    local data = file:read("a")
    file:close()
    return data, mime
end

local function write(name, data)
    if not io or not io.open then
        return false
    end
    local file = io.open(DIR .. name, "wb")
    if not file then
        return false
    end
    file:write(data)
    file:close()
    return true
end

local function move(from, name)
    if os and os.rename and os.rename(from, DIR .. name) then
        return true
    end
    if not io or not io.open then
        return false
    end
    local src = io.open(from, "rb")
    if not src then
        return false
    end
    local data = src:read("a")
    src:close()
    if not write(name, data) then
        return false
    end
    pcall(os.remove, from)
    return true
end

local function drop(name)
    if Media.valid(name) and os and os.remove then
        pcall(os.remove, DIR .. name)
    end
end

local function saveUri(uri, late, cb)
    CreateThread(function()
        local start, mime = LogBase64.payload(uri)
        local ext = mime == "image/webp" and "webp" or mime == "image/png" and "png" or "jpg"
        local parts = {}
        for p = start, #uri, CHUNK do
            if late() then
                return cb(nil)
            end
            parts[#parts + 1] = LogBase64.decode(uri, p, math.min(#uri, p + CHUNK - 1))
            Wait(0)
        end
        if late() then
            return cb(nil)
        end
        local name = newName(ext)
        cb(write(name, table.concat(parts)) and name or nil)
    end)
end

local function once(cb, timeout)
    local done = false
    local function finish(value, ...)
        if done then
            if type(value) == "string" then
                drop(value)
            end
            return
        end
        done = true
        cb(value, ...)
    end
    SetTimeout(timeout, function()
        finish(nil, "timeout")
    end)
    return finish, function()
        return done
    end
end

local function uriFrom(a, b)
    if type(a) == "string" and a:sub(1, 5) == "data:" then
        return a
    end
    if type(b) == "string" and b:sub(1, 5) == "data:" then
        return b
    end
    return nil
end

local function capture(src, width, height, finish)
    local provider = Media.provider()
    local cfg = Config.Screenshots
    if provider == "screencapture" then
        local ok, err = pcall(function()
            exports.screencapture:serverCapture(src, { encoding = cfg.Encoding or "webp", quality = cfg.Quality, maxWidth = width, maxHeight = height }, function(a, b)
                local uri = uriFrom(a, b)
                if uri then
                    finish(uri)
                else
                    finish(nil, "error")
                end
            end, "base64")
        end)
        if not ok then
            finish(nil, "error: " .. tostring(err))
        end
        return
    end
    if provider == "screenshot-basic" then
        local ok, err = pcall(function()
            exports["screenshot-basic"]:requestClientScreenshot(src, { encoding = "jpg", quality = cfg.Quality }, function(e, data)
                if e or not data then
                    finish(nil, "error")
                else
                    finish(data)
                end
            end)
        end)
        if not ok then
            finish(nil, "error: " .. tostring(err))
        end
        return
    end
    finish(nil, "none")
end

function Media.image(src, cb, force)
    local cfg = Config.Screenshots
    if not cfg.Enabled or not Media.provider() then
        return cb(nil, "off")
    end
    local now = os.time()
    if not force and (imageCooldown[src] or 0) > now then
        return cb(nil, "cooldown")
    end
    imageCooldown[src] = now + (cfg.Cooldown or 10)
    local finish, late = once(cb, cfg.Timeout or 8000)
    capture(src, cfg.MaxWidth or 1280, cfg.MaxHeight or 720, function(uri, err)
        if not uri then
            return finish(nil, err)
        end
        if late() then
            return
        end
        saveUri(uri, late, function(name)
            if name then
                finish(name)
            else
                finish(nil, late() and "timeout" or "write")
            end
        end)
    end)
end

function Media.probe(src, cb)
    local finish = once(cb, Config.Guard.ProbeTimeout or 20000)
    capture(src, 160, 90, function(uri, err)
        finish(uri ~= nil, err)
    end)
end

function Media.video(src, seconds, cb)
    local cfg = Config.Video
    if not cfg.Enabled or Media.provider() ~= "screencapture" then
        return cb(nil, "off")
    end
    local now = os.time()
    if (videoCooldown[src] or 0) > now then
        return cb(nil, "cooldown")
    end
    seconds = math.max(1, math.min(cfg.MaxSeconds or 15, seconds))
    videoCooldown[src] = now + (cfg.Cooldown or 120)
    local finish, late = once(cb, seconds * 1000 + (cfg.UploadTimeout or 60000))
    local ok, err = pcall(function()
        exports.screencapture:startVideoCapture(src, { duration = seconds, maxWidth = cfg.MaxWidth or 1280, maxHeight = cfg.MaxHeight or 720 }, function(result)
            if type(result) ~= "table" or result.status ~= "success" or type(result.filePath) ~= "string" then
                return finish(nil, type(result) == "table" and tostring(result.error or result.status) or "error")
            end
            if late() then
                if os and os.remove and result.filePath:match("%.webm$") then
                    pcall(os.remove, result.filePath)
                end
                return
            end
            if (tonumber(result.bytesReceived) or 1) <= 0 then
                return finish(nil, "empty")
            end
            local name = newName("webm")
            if move(result.filePath, name) then
                finish(name)
            else
                finish(nil, "write")
            end
        end)
    end)
    if not ok then
        finish(nil, "error: " .. tostring(err))
    end
end

function Media.forget(src)
    imageCooldown[src] = nil
    videoCooldown[src] = nil
end
