Media = {}

local RESOURCE <const> = GetCurrentResourceName()
local DIR <const> = GetResourcePath(RESOURCE) .. "/media/"
local CHUNK <const> = 65536
local EXT <const> = { jpg = "image/jpeg", webp = "image/webp", png = "image/png", webm = "video/webm" }
local MB <const> = 1024 * 1024
local IMAGE_BYTES <const> = math.floor((Config.Capture and tonumber(Config.Capture.MaxImageMb) or 8) * MB)
local VIDEO_BYTES <const> = math.floor((Config.Capture and tonumber(Config.Capture.MaxVideoMb) or 64) * MB)
local SAVE_MS <const> = 30000
local WARN_MS <const> = 600000
local QUIET <const> = { off = true, cooldown = true, left = true }
local imageCooldown, videoCooldown = {}, {}
local waiting, warned = {}, {}
local seen = false
local last, previous = {}, {}

Media.TYPES = EXT

local function setup()
    return Config.Capture or {}
end

local function started(name)
    return GetResourceState(name) == "started"
end

local function own(kind)
    local c = setup().Custom or {}
    if type(c[kind]) ~= "function" then
        return nil
    end
    if (c.Resource or "") ~= "" and not started(c.Resource) then
        return nil
    end
    return c[kind]
end

local function detect()
    local want = setup().Provider or "auto"
    if want == "custom" then
        return own("Image") and "custom" or nil
    end
    if want ~= "auto" then
        return started(want) and want or nil
    end
    if started("screencapture") then
        return "screencapture"
    end
    if started("screenshot-basic") then
        return "screenshot-basic"
    end
    return nil
end

function Media.provider()
    local provider = detect()
    seen = seen or provider ~= nil
    return provider
end

---The resource the player's game has to be running, for the guard to check.
function Media.clientResource()
    local provider = Media.provider()
    if provider ~= "custom" then
        return provider
    end
    local name = (setup().Custom or {}).ClientResource
    return name ~= nil and name ~= "" and started(name) and name or nil
end

function Media.uses(name)
    local c = setup().Custom or {}
    return name == "screencapture" or name == "screenshot-basic" or name == c.Resource or name == c.ClientResource
end

local function videoProvider()
    if (setup().Provider or "auto") == "custom" then
        return own("Video") and "custom" or nil
    end
    return Media.provider() == "screencapture" and "screencapture" or nil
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

local function drop(name)
    if Media.valid(name) and os and os.remove then
        pcall(os.remove, DIR .. name)
    end
end

local function write(name, data)
    if not io or not io.open then
        return false
    end
    local file = io.open(DIR .. name, "wb")
    if not file then
        return false
    end
    local written = file:write(data)
    if not file:close() or not written then
        drop(name)
        return false
    end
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

local function recorded(path)
    local file = io and io.open and io.open(path, "rb")
    if not file then
        return true
    end
    local head = file:read(4)
    file:close()
    return LogImage.kind(head) == "webm"
end

local function once(cb, timeout)
    local done, generation = false, 0
    local job = {}
    function job.finish(value, ...)
        if done then
            if type(value) == "string" then
                drop(value)
            end
            return
        end
        done = true
        cb(value, ...)
    end
    function job.late()
        return done
    end
    function job.expire(ms)
        generation = generation + 1
        local mine = generation
        SetTimeout(ms, function()
            if mine == generation then
                job.finish(nil, "timeout")
            end
        end)
    end
    job.expire(timeout)
    return job
end

local function warn(reason)
    local now = GetGameTimer()
    if warned[reason] and now - warned[reason] < WARN_MS then
        return
    end
    warned[reason] = now
    Console.warning("pictures", "a picture or clip could not be taken: %s", reason)
end

local function worked(src)
    if last.src ~= src then
        previous.src, previous.at = last.src, last.at
    end
    last.src, last.at = src, GetGameTimer()
end

---True when another player's picture came through after `since`, so the capture resource itself is fine.
function Media.worksElsewhere(src, since)
    local function other(entry)
        return entry.src ~= nil and entry.src ~= src and entry.at >= since
    end
    return other(last) or other(previous)
end

local function keep(job, data, video)
    local kind = LogImage.kind(data)
    if not kind or (kind == "webm") ~= video then
        return job.finish(nil, video and "not a video" or "not a picture")
    end
    local name = newName(kind)
    if write(name, data) then
        job.finish(name)
    else
        job.finish(nil, "write")
    end
end

local function download(job, url, limit, video)
    if not LogImage.allowed(url, setup().ImageHosts) then
        return job.finish(nil, "link not allowed")
    end
    job.arrived = true
    job.expire(SAVE_MS)
    PerformHttpRequest(url, function(status, body)
        if job.late() then
            return
        end
        if status ~= 200 or type(body) ~= "string" then
            return job.finish(nil, "download failed with " .. tostring(status))
        end
        if #body > limit then
            return job.finish(nil, "too big")
        end
        keep(job, body, video)
    end, "GET", "", {}, { followLocation = false })
end

local function receive(job, result, reason, video)
    if job.late() then
        return
    end
    local limit = video and VIDEO_BYTES or IMAGE_BYTES
    if type(result) ~= "string" or result == "" then
        return job.finish(nil, reason or "error")
    end
    if result:sub(1, 5) ~= "data:" then
        return download(job, result, limit, video)
    end
    if #result > limit // 3 * 4 + 256 then
        return job.finish(nil, "too big")
    end
    local marker = result:find(";base64,", 1, true)
    if not marker then
        return job.finish(nil, video and "not a video" or "not a picture")
    end
    job.arrived = true
    job.expire(SAVE_MS + #result // CHUNK * 100)
    CreateThread(function()
        local start = marker + 8
        local parts = {}
        for p = start, #result, CHUNK do
            if job.late() then
                return
            end
            parts[#parts + 1] = LogBase64.decode(result, p, math.min(#result, p + CHUNK - 1))
            Wait(0)
        end
        if not job.late() then
            keep(job, table.concat(parts), video)
        end
    end)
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

---Runs a custom function on its own thread, so it may wait.
local function call(fn, src, options, done)
    CreateThread(function()
        local ok, err = pcall(fn, src, options, done)
        if not ok then
            done(nil, "error: " .. tostring(err))
        end
    end)
end

local PROVIDERS <const> = {
    screencapture = function(src, options, done)
        exports.screencapture:serverCapture(src, { encoding = options.encoding, quality = options.quality, maxWidth = options.width, maxHeight = options.height }, function(a, b)
            done(uriFrom(a, b), "error")
        end, "base64")
    end,
    ["screenshot-basic"] = function(src, options, done)
        exports["screenshot-basic"]:requestClientScreenshot(src, { encoding = "jpg", quality = options.quality }, function(err, data)
            done(not err and uriFrom(data) or nil, "error")
        end)
    end,
    custom = function(src, options, done)
        call(own("Image"), src, options, done)
    end,
}

local function take(src, options, done)
    local provider = Media.provider()
    local order = { provider }
    if provider == "screencapture" and (setup().Provider or "auto") == "auto" and started("screenshot-basic") then
        order[2] = "screenshot-basic"
    end
    local reason = "none"
    local function try(i)
        local name = order[i]
        if not name then
            return done(nil, reason)
        end
        local answered = false
        local function answer(result, why)
            if answered then
                return
            end
            answered = true
            if result == nil and order[i + 1] then
                reason = why
                return try(i + 1)
            end
            done(result, why)
        end
        local ok, err = pcall(PROVIDERS[name], src, options, answer)
        if not ok then
            answer(nil, "error: " .. tostring(err))
        end
    end
    try(1)
end

function Media.image(src, cb, force)
    local cfg = Config.Screenshots
    if not cfg.Enabled then
        return cb(nil, "off")
    end
    if not Media.provider() then
        if not seen and (setup().Provider or "auto") == "auto" then
            return cb(nil, "off")
        end
        warn("unavailable")
        return cb(nil, "unavailable")
    end
    local now = os.time()
    if not force and (imageCooldown[src] or 0) > now then
        return cb(nil, "cooldown")
    end
    imageCooldown[src] = now + (cfg.Cooldown or 10)
    local job
    job = once(function(name, err)
        if waiting[src] then
            waiting[src][job] = nil
        end
        if name then
            worked(src)
        elseif not QUIET[err] then
            warn(err)
        end
        cb(name, err)
    end, cfg.Timeout or 8000)
    waiting[src] = waiting[src] or {}
    waiting[src][job] = true
    local options = {
        width = cfg.MaxWidth or 1280,
        height = cfg.MaxHeight or 720,
        quality = cfg.Quality,
        encoding = cfg.Encoding or "webp",
        timeout = cfg.Timeout or 8000,
        probe = false,
    }
    take(src, options, function(result, reason)
        receive(job, result, reason, false)
    end)
end

function Media.probe(src, cb)
    local timeout = Config.Guard.ProbeTimeout or 20000
    local job = once(function(ok, err)
        cb(ok == true, err)
    end, timeout)
    take(src, { width = 160, height = 90, quality = Config.Screenshots.Quality, encoding = Config.Screenshots.Encoding or "webp", timeout = timeout, probe = true }, function(result, reason)
        if type(result) == "string" and result ~= "" then
            worked(src)
            job.finish(true)
        else
            job.finish(false, reason or "error")
        end
    end)
end

function Media.video(src, seconds, cb)
    local cfg = Config.Video
    local provider = videoProvider()
    if not cfg.Enabled or not provider then
        return cb(nil, "off")
    end
    local now = os.time()
    if (videoCooldown[src] or 0) > now then
        return cb(nil, "cooldown")
    end
    seconds = math.max(1, math.min(cfg.MaxSeconds or 15, seconds))
    videoCooldown[src] = now + (cfg.Cooldown or 120)
    local job = once(function(name, err)
        if not name and not QUIET[err] then
            warn(err)
        end
        cb(name, err)
    end, seconds * 1000 + (cfg.UploadTimeout or 60000))
    local width, height = cfg.MaxWidth or 1280, cfg.MaxHeight or 720
    if provider == "custom" then
        local answered = false
        return call(own("Video"), src, { seconds = seconds, width = width, height = height }, function(result, reason)
            if not answered then
                answered = true
                receive(job, result, reason, true)
            end
        end)
    end
    local ok, err = pcall(function()
        exports.screencapture:startVideoCapture(src, { duration = seconds, maxWidth = width, maxHeight = height }, function(result)
            if type(result) ~= "table" or result.status ~= "success" or type(result.filePath) ~= "string" then
                return job.finish(nil, type(result) == "table" and tostring(result.error or result.status) or "error")
            end
            if job.late() then
                if os and os.remove and result.filePath:match("%.webm$") then
                    pcall(os.remove, result.filePath)
                end
                return
            end
            if (tonumber(result.bytesReceived) or 1) <= 0 then
                return job.finish(nil, "empty")
            end
            if not recorded(result.filePath) then
                pcall(os.remove, result.filePath)
                return job.finish(nil, "not a video")
            end
            local name = newName("webm")
            if move(result.filePath, name) then
                job.finish(name)
            else
                job.finish(nil, "write")
            end
        end)
    end)
    if not ok then
        job.finish(nil, "error: " .. tostring(err))
    end
end

function Media.forget(src)
    imageCooldown[src] = nil
    videoCooldown[src] = nil
    local jobs = waiting[src]
    waiting[src] = nil
    if jobs then
        for job in pairs(jobs) do
            if not job.arrived then
                job.finish(nil, "left")
            end
        end
    end
end

SetTimeout(60000, function()
    local wanted = (setup().Provider or "auto") ~= "auto"
    for _, category in pairs(Config.Categories or {}) do
        wanted = wanted or category.screenshot == true
    end
    if Config.Screenshots.Enabled and wanted and not Media.provider() then
        Console.warning("pictures", "logs are kept without pictures, the capture provider %s is not running", setup().Provider or "auto")
    end
end)
