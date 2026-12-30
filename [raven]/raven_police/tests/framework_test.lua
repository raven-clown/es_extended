--@ What config.framework.server.lua asks the core for when a prisoner changes the dimension

local asked, bucket

local function boot(setDimension)
    asked, bucket = {}, 0
    Config = { Locale = {} }
    RavenNotice = { new = function() return {} end }
    SetPlayerRoutingBucket = function(id, to) bucket = { id, to } end
    exports = { raven_core = {
        getSharedObject = function() return {} end,
        setDimension = setDimension and function(_, ...)
            asked[#asked + 1] = { ... }
            return setDimension()
        end,
    } }
    load_module("raven_police/config/functions/config.framework.server.lua")
end

test("the core changes the dimension of a prisoner, so other scripts hear of it", function()
    boot(function() return true end)
    Config.FrameworkDimension(2, 40)
    eq({ asked, bucket }, { { { 2, 40, { vehicles = "leave", force = true } } }, 0 })
end)

test("without the dimensions of the core a prisoner is moved all the same", function()
    boot()
    Config.FrameworkDimension(2, 40)
    eq(bucket, { 2, 40 })
    boot(function() return false, "unknown" end)
    Config.FrameworkDimension(2, 40)
    eq(bucket, { 2, 40 })
end)
