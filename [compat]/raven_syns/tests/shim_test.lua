local own, asked = {}, {}

test("the_old_export_reaches_raven_weather", function()
    exports = setmetatable({ raven_weather = { weatherUpdate = function(_, name)
        asked[#asked + 1] = name
        return true
    end } }, { __call = function(_, name, fn)
        own[name] = fn
    end })
    load_module("raven_syns/server.lua")
    eq(own.weatherUpdate("RAIN"), true)
    eq(asked, { "RAIN" })
end)
