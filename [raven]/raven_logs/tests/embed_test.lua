local Id = load_module("raven_logs/server/lib/id.lua")
local Embed = load_module("raven_logs/server/lib/embed.lua")

local L = {
    player = "PLAYER INFORMATION", target = "TARGET INFORMATION", character = "Character", steam = "Steam",
    discord = "Discord", license = "License", identifier = "Identifier", fivem = "FiveM", coords = "Coordinates", dimension = "Dimension",
}
local OPTS = { labels = L, colors = { default = 1, red = 2 }, server = "raven", shotUrl = function(n) return "http://x/media/" .. n end }
local ID = 1700000000 * 100000 + 7

local function actor()
    return { src = 12, name = "SteamName", char = "John Doe", license = "license:abc", identifier = "char1:abc", steam = "steam:110000100000001", discord = "discord:123456789", coords = { x = 1, y = 2, z = 3, w = 90 }, bucket = 0 }
end

test("build_full_embed_like_the_example", function()
    local e, size = Embed.build({ id = ID, event = "flag:speed", title = "Speed", message = "too fast", color = "red", actor = actor(), shot = "ab12.webp" }, OPTS)
    eq(e.title, "Speed")
    eq(e.color, 2)
    eq(e.author.name, "John Doe [12]")
    eq(e.description, "```\ntoo fast\n```")
    eq(e.image.url, "http://x/media/ab12.webp")
    eq(e.fields[1].name, "PLAYER INFORMATION")
    local block = e.fields[1].value
    eq(block:find("<@123456789>", 1, true) ~= nil, true)
    eq(block:find("`license:abc`", 1, true) ~= nil, true)
    eq(block:find("vector4(1.00, 2.00, 3.00, 90.00)", 1, true) ~= nil, true)
    eq(e.footer.text, "raven | #" .. ID .. " | flag:speed | 2023-11-14 22:13:20 UTC")
    eq(e.timestamp, "2023-11-14T22:13:20Z")
    eq(size <= 6000, true)
end)

test("player_names_cannot_add_links_formatting_or_fake_lines_to_the_block", function()
    local p = actor()
    p.char = "[free money](http://evil.example) **x**"
    p.name = "a\n**License:** `license:fake`"
    local e = Embed.build({ id = ID, event = "x", actor = p }, OPTS)
    local block = e.fields[1].value
    eq(block:find("](http", 1, true), nil)
    eq(block:find("\\[free money\\]\\(http\\://evil.example\\) \\*\\*x\\*\\*", 1, true) ~= nil, true)
    eq(block:find("http://", 1, true), nil)
    eq(select(2, block:gsub("\n", "")), 6)
    eq(block:find("a \\*\\*License\\:\\*\\* \\`license\\:fake\\`", 1, true) ~= nil, true)
    eq(e.author.name, "[free money](http://evil.example) **x** [12]")
end)

test("no_fields_key_when_empty", function()
    local e = Embed.build({ id = ID, event = "x", title = "t" }, OPTS)
    eq(e.fields, nil)
    eq(e.author, nil)
    eq(e.description, nil)
end)

test("unknown_color_falls_back_to_default", function()
    local e = Embed.build({ id = ID, event = "x", color = "nope" }, OPTS)
    eq(e.color, 1)
end)

test("backticks_in_message_cannot_close_the_code_block", function()
    local e = Embed.build({ id = ID, event = "x", message = "a```b" }, OPTS)
    eq(e.description, "```\na'''b\n```")
end)

test("clip_counts_thai_characters_not_bytes", function()
    local thai = string.rep("ก", 300)
    local e = Embed.build({ id = ID, event = "x", title = thai }, OPTS)
    eq(utf8.len(e.title), 256)
    eq(e.title:sub(-3), "...")
end)

test("embed_never_exceeds_6000_characters", function()
    local fields = {}
    for i = 1, 30 do
        fields[i] = { name = "field " .. i, value = string.rep("v", 1024) }
    end
    local e, size = Embed.build({ id = ID, event = "x", message = string.rep("m", 5000), fields = fields, actor = actor() }, OPTS)
    eq(size <= 6000, true)
    eq(Embed.size(e), size)
    eq(#e.fields <= 25, true)
end)

test("take_stops_at_ten_embeds", function()
    local q = {}
    for i = 1, 15 do
        q[i] = { size = 100 }
    end
    eq(Embed.take(q, 1, 15, 10, 6000), 10)
    eq(Embed.take(q, 11, 15, 10, 6000), 5)
end)

test("take_stops_before_6000_characters_but_always_sends_one", function()
    local q = { { size = 3000 }, { size = 2500 }, { size = 1000 }, { size = 5900 } }
    eq(Embed.take(q, 1, 4, 10, 6000), 2)
    eq(Embed.take(q, 3, 4, 10, 6000), 1)
    eq(Embed.take(q, 4, 4, 10, 6000), 1)
end)

test("payload_keeps_mentions_off_as_a_json_array", function()
    json = { encode = function(t) return '{"username":"' .. t.username .. '","embeds":[]}' end }
    local body = Embed.payload({}, "raven_logs")
    eq(body, '{"allowed_mentions":{"parse":[]},"username":"raven_logs","embeds":[]}')
end)

test("id_is_time_based_and_unique", function()
    Id.reset()
    local a = Id.next(1000)
    local b = Id.next(1000)
    local c = Id.next(999)
    eq(a, 1000 * 100000)
    eq(b, a + 1)
    eq(c, b + 1)
    eq(Id.time(b), 1000)
    Id.seed(5000 * 100000 + 3)
    eq(Id.next(1000), 5000 * 100000 + 4)
    eq(Id.next(6000), 6000 * 100000)
end)

test("a_recorded_clip_is_linked_from_the_embed", function()
    local e = Embed.build({ id = ID, event = "e", title = "t", clip = "ab12.webm" }, OPTS)
    eq(e.fields[1].value, "http://x/media/ab12.webm")
end)

test("a_hex_color_is_used_as_is", function()
    eq(Embed.build({ id = ID, event = "x", color = "ff0000" }, OPTS).color, 16711680)
    eq(Embed.build({ id = ID, event = "x", color = "#0aaffb" }, OPTS).color, 700411)
    eq(Embed.build({ id = ID, event = "x", color = "fff" }, OPTS).color, OPTS.colors.default)
end)

test("a_public_log_shows_nothing_about_the_players", function()
    local e = Embed.build({ id = ID, event = "x", public = true, actor = actor(), target = actor(), fields = { { name = "Prize", value = "car" } } }, OPTS)
    eq(e.author, nil)
    eq(#e.fields, 1)
    eq(e.fields[1].name, "Prize")
end)

test("a_linked_picture_is_shown_unless_one_was_taken", function()
    eq(Embed.build({ id = ID, event = "x", image = "https://example.test/a.png" }, OPTS).image, { url = "https://example.test/a.png" })
    eq(Embed.build({ id = ID, event = "x", image = "https://example.test/a.png", shot = "ab12.webp" }, OPTS).image.url, OPTS.shotUrl("ab12.webp"))
end)

test("player_and_target_sit_side_by_side", function()
    local e = Embed.build({ id = ID, event = "x", actor = actor(), target = actor() }, OPTS)
    eq({ e.fields[1].inline, e.fields[2].inline }, { true, true })
    eq(Embed.build({ id = ID, event = "x", actor = actor() }, OPTS).fields[1].inline, nil)
end)
