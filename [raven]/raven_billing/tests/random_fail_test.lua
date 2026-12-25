load_module("raven_billing/tests/fuzz.lua")

test("thousands of random requests while the database fails now and then", function()
    H.fuzz(21, 27, 0.04)
end)
