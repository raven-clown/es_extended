test("minigames_look_matches_the_shared_file", function()
    eq(__read("raven_minigames/web/src/styles/depth.css"), __read("ui/depth.css"))
end)
