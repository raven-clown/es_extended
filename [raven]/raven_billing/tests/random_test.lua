load_module("raven_billing/tests/fuzz.lua")

test("thousands of random requests", function()
    H.fuzz(1, 15)
end)
