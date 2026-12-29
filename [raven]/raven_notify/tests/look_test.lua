load_module("raven_notify/shared/domain/look.lua")

local function all(name, own)
    local out = { messages = name, items = name, announce = name, countdown = name, prompt = name, progress = name }
    for part, design in pairs(own or {}) do
        out[part] = design
    end
    return out
end

test("one_design_is_for_every_part", function()
    local designs, problems = RavenLook.designs({ design = "medal" })
    eq({ designs, problems }, { all("medal"), {} })
end)

test("a_part_can_have_its_own", function()
    eq(RavenLook.designs({ design = "rail", designs = { items = "medal", prompt = "card" } }), all("rail", { items = "medal", prompt = "card" }))
end)

test("a_config_without_a_choice_keeps_the_panels", function()
    for _, look in ipairs({ false, {}, { scale = 1.0 } }) do
        local designs, problems = RavenLook.designs(look or nil)
        eq({ designs, problems }, { all("card"), {} })
    end
end)

test("a_name_that_does_not_exist_is_said_and_takes_the_next_best", function()
    local designs, problems = RavenLook.designs({ design = "medal", designs = { items = "Medal", mesages = "rail", prompt = 5 } })
    eq(designs, all("medal"))
    eq(#problems, 3)
    eq(problems[1], 'Config.Look.designs.items is "Medal", use one of: medal, float, rail, type, shade, card')
    eq(problems[2], "Config.Look.designs.prompt is 5, use one of: medal, float, rail, type, shade, card")
    eq(problems[3], 'Config.Look.designs has no part named "mesages", use: messages, items, announce, countdown, prompt, progress')
    eq({ RavenLook.designs({ design = "medal", designs = "rail" }) }, { all("medal"), { 'Config.Look.designs is "rail", it has to be a table with a design for each part' } })
    designs, problems = RavenLook.designs({ design = "glass" })
    eq({ designs, #problems }, { all("card"), 1 })
end)

test("notify_look_matches_the_shared_file", function()
    eq(__read("raven_notify/web/src/styles/depth.css"), __read("ui/depth.css"))
end)
