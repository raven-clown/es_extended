function AddEventHandler() end
load_module("nc_discordlogs/forward.lua")
local Convert = load_module("nc_discordlogs/convert.lua")

local function config()
    return {
        DefaultMessageData = { username = "City Bot", avatar = "", color = "67b1ba" },
        GeneralWebhooks = {
            login = { webhook = "https://d/login", title = "%s came in", color = "ffffff" },
            logout = { webhook = "", title = "%s left", color = "000000" },
            death = { webhook = "https://d/death", title = "%s died", color = "ff0000", screenshot = true, description = { target = "by %s with %s", no_target = "by %s" }, blocked_zone = { { coords = { x = 1, y = 2, z = 3 }, radius = 10 } } },
            chat = { webhook = "https://d/chat", title = "%s said", description = "%s", color = "ffffff" },
        },
        Webhooks = { bankDeposit = "https://d/bank", ["police:invite"] = "https://d/police", empty = "" },
        ServerWillSendToDiscord = function(options)
            return options.webhook ~= "https://d/police"
        end,
    }
end

local function by(list, key)
    local out = {}
    for _, item in ipairs(list) do
        out[item[key]] = item.def
    end
    return out
end

test("every_webhook_in_the_old_config_gets_its_own_channel", function()
    local routes = by(Convert.setup(config()).routes, "name")
    eq(routes.nc_bankdeposit.url, "https://d/bank")
    eq(routes.nc_bankdeposit.username, "City Bot")
    eq(routes.nc_police_invite.url, "https://d/police")
    eq(routes.nc_empty.url, "")
    eq(routes.nc_login.url, "https://d/login")
    eq(routes.nc_logout.url, "")
end)

test("join_death_and_chat_settings_apply_to_the_built_in_logs", function()
    local builtins = by(Convert.setup(config()).builtins, "event")
    eq(builtins.join.category, "nc_login")
    eq(builtins.join.title, "%s came in")
    eq(builtins.leave, nil)
    eq(builtins.death.target, "by %s with %s")
    eq(builtins.death.noTarget, "by %s")
    eq(builtins.death.screenshot, true)
    eq(builtins.death.zones[1].radius, 10)
    eq(builtins.chat.text, "%s")
    eq(builtins.death.allow({ action = "death" }), true)
end)

test("the_hook_sees_the_old_webhook_of_a_built_in_log", function()
    local seen
    local mine = config()
    mine.ServerWillSendToDiscord = function(options)
        seen = options
        return options.action ~= "death"
    end
    local death = by(Convert.setup(mine).builtins, "event").death
    eq(death.allow({ action = "death", playerId = 3 }), false)
    eq(seen.webhook, "https://d/death")
    eq(seen.playerId, 3)
    eq(death.allow(nil), true)
end)

test("a_server_log_keeps_every_part", function()
    local out = Convert.input({
        webhook = "bankDeposit",
        xPlayer = { source = 3, getName = function() end },
        xTarget = 8,
        message = "put money in",
        description = "500",
        fields = { { name = "Account", value = "bank" } },
        color = "ff0000",
        public = false,
        imageURL = "https://example.test/a.png",
    }, config(), "some_bank")
    eq(out.category, "nc_bankdeposit")
    eq(out.event, "bankDeposit")
    eq(out.title, "put money in")
    eq(out.message, "500")
    eq(out.actor, 3)
    eq(out.target, 8)
    eq(out.fields[1].value, "bank")
    eq(out.color, "ff0000")
    eq(out.public, nil)
    eq(out.screenshot, nil)
    eq(out.discord, nil)
    eq(out.image, "https://example.test/a.png")
    eq(out.data, { from = "nc_discordlogs", webhook = "bankDeposit", resource = "some_bank" })
end)

test("title_and_message_together_keep_both", function()
    local out = Convert.input({ webhook = "x", title = "Head", message = "first", description = "second" }, config())
    eq(out.title, "Head")
    eq(out.message, "first\nsecond")
    eq(out.color, "67b1ba")
end)

test("a_player_id_without_xplayer_works", function()
    local out = Convert.input({ webhook = "x", playerId = "4", targetId = 5, public = true, screenshot = true }, config())
    eq(out.actor, 4)
    eq(out.target, 5)
    eq(out.public, true)
    eq(out.screenshot, true)
end)

test("the_old_before_send_hook_can_keep_a_log_off_discord", function()
    eq(Convert.input({ webhook = "police:invite" }, config()).discord, false)
    local broken = config()
    broken.ServerWillSendToDiscord = function()
        error("old code")
    end
    eq(Convert.input({ webhook = "bankDeposit" }, broken).discord, nil)
end)

test("a_log_without_a_webhook_name_is_ignored", function()
    eq(Convert.input({ title = "x" }, config()), nil)
    eq(Convert.input("text", config()), nil)
end)

test("a_players_game_needs_an_allowed_name", function()
    local out, blocked = Convert.client({ webhook = "bankDeposit", title = "fake" }, config(), { ClientLogs = {} }, 7)
    eq(out, nil)
    eq(blocked, "bankDeposit")
end)

test("a_players_game_speaks_only_for_itself", function()
    local out = Convert.client({ webhook = "garageSpawn", title = "spawned", xPlayer = 2, playerId = 2, xTarget = 3, targetId = 3, public = true, imageURL = "https://example.test/x.png", screenshot = true, fields = { { name = "Plate", value = "A" } } }, config(), { ClientLogs = { garageSpawn = true } }, 7)
    eq(out.actor, 7)
    eq(out.target, nil)
    eq(out.public, nil)
    eq(out.image, nil)
    eq(out.screenshot, true)
    eq(out.fields[1].name, "Sent by")
    eq(out.fields[2].name, "Plate")
    eq(out.data.from, "nc_discordlogs client")
end)

test("names_that_would_share_a_category_are_kept_apart", function()
    local mine = config()
    mine.Webhooks = { ["police:put"] = "https://d/a", police_put = "https://d/b", death = "https://d/c" }
    local byUrl = {}
    for _, route in ipairs(Convert.setup(mine).routes) do
        byUrl[route.def.url] = route.name
    end
    eq(byUrl["https://d/a"] ~= byUrl["https://d/b"], true)
    eq(byUrl["https://d/death"], "nc_death")
    eq(byUrl["https://d/c"] ~= "nc_death", true)
    eq(Convert.input({ webhook = "police:put" }, mine).category, byUrl["https://d/a"])
    eq(Convert.input({ webhook = "police_put" }, mine).category, byUrl["https://d/b"])
    eq(Convert.input({ webhook = "death" }, mine).category, byUrl["https://d/c"])
    local other = Convert.input({ webhook = "Police_Put" }, mine).category
    eq(other ~= byUrl["https://d/a"] and other ~= byUrl["https://d/b"], true)
end)

test("an_empty_webhook_never_releases_a_channel_another_entry_sets", function()
    local mine = config()
    mine.Webhooks = { login = "https://d/custom", death = "", typo = "htps://d/x" }
    mine.GeneralWebhooks.login.webhook = ""
    local order = {}
    for _, route in ipairs(Convert.setup(mine).routes) do
        order[#order + 1] = route.name .. " " .. route.def.url
        eq(route.name == "nc_typo", false)
    end
    local text = table.concat(order, "|")
    eq(text:find("nc_login |", 1, true), nil)
    eq(text:find("nc_login https://d/custom", 1, true) ~= nil, true)
    eq(text:find("nc_death |", 1, true), nil)
end)
