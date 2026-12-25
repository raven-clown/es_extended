load_module("raven_billing/tests/fuzz.lua")

test("random crashes in the middle of everything", function()
    H.crashes(41, 140)
end)
