test("crafting_look_matches_the_shared_file", function()
    eq(__read("raven_crafting/web/src/styles/depth.css"), __read("ui/depth.css"))
end)
