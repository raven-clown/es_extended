load_module("raven_billing/tests/fuzz.lua")

test("thousands of other random requests while the database fails now and then", function()
    H.fuzz(28, 35, 0.04)
end)
