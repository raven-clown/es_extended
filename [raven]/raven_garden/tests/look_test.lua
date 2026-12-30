test("garden_look_matches_the_shared_file", function()
    eq(__read("raven_garden/web/src/styles/depth.css"), __read("ui/depth.css"))
end)
