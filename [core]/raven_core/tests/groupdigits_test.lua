ESX = {}
Config = { Locale = "en" }

GetCurrentResourceName = function() return "raven_core" end
LoadResourceFile = function(_, path) return __read("raven_core/" .. path) end

load_module("raven_core/locale.lua")
load_module("raven_core/shared/modules/math.lua")

local group = ESX.Math.GroupDigits

test("groupdigits: zero", function()
    eq(group(0), "0")
end)

test("groupdigits: three digits stay as is", function()
    eq(group(123), "123")
end)

test("groupdigits: four digits", function()
    eq(group(1234), "1,234")
end)

test("groupdigits: seven digits", function()
    eq(group(1234567), "1,234,567")
end)

test("groupdigits: negative", function()
    eq(group(-1234567), "-1,234,567")
end)

test("groupdigits: decimals kept", function()
    eq(group("1234.56"), "1,234.56")
end)

test("groupdigits: currency prefix", function()
    eq(group("$1000"), "$1,000")
end)

test("groupdigits: six digits", function()
    eq(group(100000), "100,000")
end)

test("groupdigits: uses the locale symbol", function()
    local saved = TranslateCap
    TranslateCap = function() return ".", 0 end
    local ok, out = pcall(group, 1234567)
    TranslateCap = saved
    eq(ok, true)
    eq(out, "1.234.567")
end)

test("groupdigits: no digit errors", function()
    eq(pcall(group, "abc"), false)
end)
