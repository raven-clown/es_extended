test("menu_look_matches_the_shared_file", function()
    eq(__read("raven_menu/web/src/depth.css"), __read("ui/depth.css"))
end)
