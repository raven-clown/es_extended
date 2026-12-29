test("billing_look_matches_the_shared_file", function()
    eq(__read("raven_billing/web/src/styles/depth.css"), __read("ui/depth.css"))
end)
