local realOs = os
local writes, removes, renames, timers, captures, videos, downloads = {}, {}, {}, {}, {}, {}, {}
local onDecode
local clock = 1

io = {
    open = function(path, mode)
        if mode == "wb" then
            return {
                write = function(_, data) writes[#writes + 1] = { path = path, data = data } return true end,
                close = function() return true end,
            }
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
function GetGameTimer() return clock end
function GetResourceState(name) return name == "screencapture" and "started" or "missing" end
local delays = {}
function SetTimeout(ms, fn) timers[#timers + 1] = fn delays[#timers] = ms end
function CreateThread(fn) fn() end
function Wait() end
function PerformHttpRequest(url, cb, _, _, _, options)
    downloads[#downloads + 1] = { url = url, cb = cb, options = options }
end

LogSha256 = { digest = function() return "s" end, hmac = function() return ("ab"):rep(20) end }
LogBase64 = {
    payload = function() return 23, "image/webp" end,
    decode = function()
        if onDecode then onDecode() end
        return "RIFF0000WEBPVP8 "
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

load_module("raven_logs/shared/domain/image.lua")
load_module("raven_logs/server/media.lua")

local URI = "data:image/webp;base64,QUJD"

local function reset()
    writes, removes, renames, timers, captures, videos, downloads = {}, {}, {}, {}, {}, {}, {}
    onDecode = nil
    Config.Capture = nil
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
    onDecode = function() timers[#timers]() end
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

test("the_capture_deadline_does_not_cut_off_a_picture_that_arrived", function()
    reset()
    local got
    Media.image(6, function(name) got = name end, true)
    onDecode = function() timers[1]() end
    captures[1](URI .. ("A"):rep(70000))
    eq(#writes, 1)
    eq(got ~= nil, true)
end)

test("a_custom_resource_can_take_the_picture", function()
    reset()
    local options
    Config.Capture = { Provider = "custom", Custom = { Image = function(_, o, done) options = o done(URI) end } }
    local got
    Media.image(11, function(name) got = name end, true)
    eq(Media.provider(), "custom")
    eq(options.width, 1280)
    eq(got:match("%.webp$") ~= nil, true)
    eq(#captures, 0)
end)

test("a_custom_resource_that_is_not_running_is_not_used", function()
    reset()
    Config.Capture = { Provider = "custom", Custom = { Resource = "my-camera", Image = function() end } }
    eq(Media.provider(), nil)
    Config.Capture = { Provider = "custom", Custom = {} }
    eq(Media.provider(), nil)
    Config.Capture = { Provider = "screenshot-basic" }
    eq(Media.provider(), nil)
end)

test("a_custom_link_is_downloaded_only_from_a_listed_host", function()
    reset()
    local link = "https://other.example.com/a.png"
    Config.Capture = { Provider = "custom", ImageHosts = { "img.example.com" }, Custom = { Image = function(_, _, done) done(link) end } }
    local calls = {}
    local function note(name, err) calls[#calls + 1] = { name = name, err = err } end
    Media.image(12, note, true)
    eq(#downloads, 0)
    eq(calls[1].err, "link not allowed")
    link = "https://img.example.com/a.png"
    Media.image(13, note, true)
    eq(downloads[1].url, link)
    eq(downloads[1].options.followLocation, false)
    downloads[1].cb(200, "\x89PNG\r\n\x1a\nrest")
    eq(calls[2].name:match("%.png$") ~= nil, true)
end)

test("something_that_is_not_a_picture_is_not_kept", function()
    reset()
    Config.Capture = { Provider = "custom", ImageHosts = { "img.example.com" }, Custom = { Image = function(_, _, done) done("https://img.example.com/a") end } }
    local err
    Media.image(14, function(_, e) err = e end, true)
    downloads[1].cb(200, "<html>nope</html>")
    eq(#writes, 0)
    eq(err, "not a picture")
end)

test("a_custom_function_that_errors_ends_the_wait", function()
    reset()
    Config.Capture = { Provider = "custom", Custom = { Image = function() error("boom") end } }
    local err
    Media.image(15, function(_, e) err = e end, true)
    eq(err:find("boom", 1, true) ~= nil, true)
end)

test("a_player_who_leaves_ends_the_wait", function()
    reset()
    local calls = {}
    Media.image(16, function(name, err) calls[#calls + 1] = { name = name, err = err } end, true)
    Media.forget(16)
    captures[1](URI)
    eq(#calls, 1)
    eq(calls[1].err, "left")
    eq(#writes, 0)
end)

test("auto_falls_back_when_the_first_capture_resource_errors", function()
    reset()
    local state, first = GetResourceState, exports.screencapture.serverCapture
    GetResourceState = function() return "started" end
    exports.screencapture.serverCapture = function() error("no export") end
    local answer
    exports["screenshot-basic"] = { requestClientScreenshot = function(_, _, _, cb) answer = cb end }
    local got
    Media.image(17, function(name) got = name end, true)
    answer(false, URI)
    eq(got ~= nil, true)
    GetResourceState, exports.screencapture.serverCapture = state, first
    exports["screenshot-basic"] = nil
end)

test("another_players_picture_proves_capture_works", function()
    reset()
    clock = 1000
    Media.image(21, function() end, true)
    captures[1](URI)
    eq(Media.worksElsewhere(22, 1000), true)
    eq(Media.worksElsewhere(21, 1000), false)
    eq(Media.worksElsewhere(22, 1001), false)
    clock = 1
end)

test("a_custom_clip_link_is_saved", function()
    reset()
    Config.Capture = { Provider = "custom", ImageHosts = { "v.example.com" }, Custom = { Video = function(_, _, done) done("https://v.example.com/a.webm") end } }
    local got
    Media.video(31, 5, function(name) got = name end)
    downloads[1].cb(200, "\x1A\x45\xDF\xA3rest")
    eq(got:match("%.webm$") ~= nil, true)
    eq(#videos, 0)
end)

test("a_client_resource_that_is_not_running_is_not_asked_for", function()
    reset()
    Config.Capture = { Provider = "custom", Custom = { ClientResource = "cam_client", Image = function() end } }
    eq(Media.clientResource(), nil)
    Config.Capture.Custom.ClientResource = "screencapture"
    eq(Media.clientResource(), "screencapture")
end)

test("a_picture_that_already_arrived_is_kept_when_the_player_leaves", function()
    reset()
    Config.Capture = { Provider = "custom", ImageHosts = { "img.example.com" }, Custom = { Image = function(_, _, done) done("https://img.example.com/a.png") end } }
    local got
    Media.image(41, function(name, err) got = { name = name, err = err } end, true)
    Media.forget(41)
    eq(got, nil)
    downloads[1].cb(200, "\x89PNG\r\n\x1a\nrest")
    eq(got.name:match("%.png$") ~= nil, true)
end)

test("only_the_first_answer_counts", function()
    reset()
    Config.Capture = { Provider = "custom", ImageHosts = { "img.example.com" }, Custom = { Image = function(_, _, done) done("https://img.example.com/a.png") error("later") end } }
    local calls = {}
    Media.image(42, function(name, err) calls[#calls + 1] = { name = name, err = err } end, true)
    eq(#calls, 0)
    downloads[1].cb(200, "\x89PNG\r\n\x1a\nrest")
    eq(#calls, 1)
    eq(calls[1].name ~= nil, true)
end)

test("commas_in_the_data_uri_type_do_not_shift_the_data", function()
    reset()
    local from
    local decode = LogBase64.decode
    LogBase64.decode = function(s, i, j) from = from or s:sub(i, j) return decode() end
    Media.image(43, function() end, true)
    captures[1]("data:image/webp;codecs=a,b;base64,QUJD")
    eq(from, "QUJD")
    LogBase64.decode = decode
end)

test("a_large_answer_gets_longer_to_be_saved", function()
    reset()
    Media.image(44, function() end, true)
    captures[1](URI .. ("A"):rep(6000000))
    eq(delays[#timers] > 36000, true)
end)

test("auto_tries_the_next_resource_when_the_first_answers_without_a_picture", function()
    reset()
    local state = GetResourceState
    GetResourceState = function() return "started" end
    local answer
    exports["screenshot-basic"] = { requestClientScreenshot = function(_, _, _, cb) answer = cb end }
    local got
    Media.image(45, function(name) got = name end, true)
    captures[1](nil)
    answer(false, URI)
    eq(got ~= nil, true)
    GetResourceState = state
    exports["screenshot-basic"] = nil
end)

test("a_capture_resource_that_goes_away_is_reported", function()
    reset()
    local state = GetResourceState
    Media.image(46, function() end, true)
    GetResourceState = function() return "stopped" end
    local err
    Media.image(47, function(_, e) err = e end, true)
    eq(err, "unavailable")
    Config.Screenshots.Enabled = false
    Media.image(48, function(_, e) err = e end, true)
    eq(err, "off")
    Config.Screenshots.Enabled = true
    GetResourceState = state
end)

test("a_recording_that_is_not_webm_is_thrown_away", function()
    reset()
    local open = io.open
    io.open = function(path, mode)
        if mode == "rb" then
            return { read = function() return "MZ\0\0" end, close = function() return true end }
        end
        return open(path, mode)
    end
    local err
    Media.video(49, 5, function(_, e) err = e end)
    videos[1]({ status = "success", filePath = "cache/clip.webm", bytesReceived = 10 })
    eq(err, "not a video")
    eq(#renames, 0)
    eq(removes, { "cache/clip.webm" })
    io.open = open
end)

test("a_capture_resource_seen_only_by_the_guard_is_still_missed", function()
    reset()
    load_module("raven_logs/server/media.lua")
    local state = GetResourceState
    eq(Media.provider(), "screencapture")
    GetResourceState = function() return "stopped" end
    local err
    Media.image(51, function(_, e) err = e end, true)
    eq(err, "unavailable")
    GetResourceState = state
end)
