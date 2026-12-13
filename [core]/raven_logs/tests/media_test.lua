local realOs = os
local writes, removes, renames, timers, captures, videos = {}, {}, {}, {}, {}, {}
local onDecode

io = {
    open = function(path, mode)
        if mode == "wb" then
            return { write = function(_, data) writes[#writes + 1] = { path = path, data = data } end, close = function() end }
        end
        return nil
    end,
}
os = setmetatable({
    remove = function(path) removes[#removes + 1] = path return true end,
    rename = function(from, to) renames[#renames + 1] = { from, to } return true end,
}, { __index = realOs })

function GetCurrentResourceName() return "raven_logs" end
function GetResourcePath() return "res" end
function GetConvar() return "" end
function GetGameTimer() return 1 end
function GetResourceState(name) return name == "screencapture" and "started" or "missing" end
function SetTimeout(_, fn) timers[#timers + 1] = fn end
function CreateThread(fn) fn() end
function Wait() end

LogSha256 = { digest = function() return "s" end, hmac = function() return ("ab"):rep(20) end }
LogBase64 = {
    payload = function() return 23, "image/webp" end,
    decode = function()
        if onDecode then onDecode() end
        return "x"
    end,
}
Config = {
    Screenshots = { Enabled = true, Timeout = 8000, Cooldown = 0 },
    Video = { Enabled = true, MaxSeconds = 15, Cooldown = 0 },
    Guard = {},
}
exports = {
    screencapture = {
        serverCapture = function(_, _, _, cb) captures[#captures + 1] = cb end,
        startVideoCapture = function(_, _, _, cb) videos[#videos + 1] = cb end,
    },
}

load_module("[core]/raven_logs/server/media.lua")

local URI = "data:image/webp;base64,QUJD"

local function reset()
    writes, removes, renames, timers, captures, videos = {}, {}, {}, {}, {}, {}
    onDecode = nil
end

test("image_on_time_is_written", function()
    reset()
    local got
    Media.image(1, function(name, err) got = { name, err } end, true)
    captures[1](URI)
    eq(#writes, 1)
    eq(got[1] ~= nil, true)
    eq(got[2], nil)
end)

test("image_after_timeout_is_not_written", function()
    reset()
    local calls = {}
    Media.image(2, function(name, err) calls[#calls + 1] = { name, err } end, true)
    timers[1]()
    captures[1](URI)
    eq(#writes, 0)
    eq(#calls, 1)
    eq(calls[1][2], "timeout")
end)

test("timeout_during_decode_stops_before_writing", function()
    reset()
    local calls = {}
    Media.image(3, function(name, err) calls[#calls + 1] = { name, err } end, true)
    onDecode = function() if timers[1] then timers[1]() timers[1] = nil end end
    captures[1](URI .. ("A"):rep(70000))
    eq(#writes, 0)
    eq(#calls, 1)
    eq(calls[1][2], "timeout")
end)

test("video_after_timeout_drops_the_temp_file", function()
    reset()
    local calls = {}
    Media.video(4, 5, function(name, err) calls[#calls + 1] = { name, err } end)
    timers[1]()
    videos[1]({ status = "success", filePath = "cache/clip.webm", bytesReceived = 10 })
    eq(#renames, 0)
    eq(removes, { "cache/clip.webm" })
    eq(#calls, 1)
    eq(calls[1][2], "timeout")
end)

test("video_on_time_is_moved", function()
    reset()
    local got
    Media.video(5, 5, function(name) got = name end)
    videos[1]({ status = "success", filePath = "cache/clip.webm", bytesReceived = 10 })
    eq(#renames, 1)
    eq(got ~= nil, true)
end)
