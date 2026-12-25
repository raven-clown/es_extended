load_module("raven_billing/tests/fuzz.lua")

--@ The other half in a file of its own, so both run at the same time
test("thousands of other random requests", function()
    H.fuzz(8, 15)
end)
