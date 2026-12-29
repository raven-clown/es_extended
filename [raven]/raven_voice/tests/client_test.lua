local kit = load_module("raven_voice/tests/kit.lua")

local PMA = "pma-voice"
local world

local function game(options)
    world = kit.client(options)
    kit.openPage()
    kit.pass(250)
    world.toServer, world.told = {}, {}
    return world
end

local function radio(channel, ids, loud) kit.fire("raven_voice:list", 1, channel, ids, loud or {}) end
local function call(channel, ids) kit.fire("raven_voice:list", 2, channel, ids, {}) end
local function talks(id, on) kit.fire("pma-voice:setTalkingOnRadio", id, on) end

local function heard(name)
    local out = {}
    for _, entry in ipairs(world.told) do if entry[1] == name then out[#out + 1] = { table.unpack(entry, 2) } end end
    return out
end

local function asked(name)
    local out = {}
    for _, entry in ipairs(world.toServer) do if entry[1] == name then out[#out + 1] = entry[2] end end
    return out
end

test("sits_in_the_channel_of_the_server_and_reaches_who_is_near", function()
    game({ people = { [2] = 3, [3] = 50 } })
    eq({ world.sits, world.target, world.reach }, { 11, 1, 3.0 })
    eq(world.targets[1].channels, { [11] = true, [12] = true })
end)

test("the_game_says_it_listens_once", function()
    world = kit.client()
    eq(asked("raven_voice:ready"), {})
    local n = 0
    for _, entry in ipairs(world.toServer) do if entry[1] == "raven_voice:ready" then n = n + 1 end end
    eq(n, 1)
end)

test("waits_for_a_number_the_server_has_not_given_yet", function()
    world = kit.client({ state = { assignedChannel = false } })
    kit.pass(500)
    eq(world.sits, nil)
    LocalPlayer.state:set("assignedChannel", 30, true)
    kit.pass(500)
    eq(world.sits, 30)
end)

test("tells_the_voice_server_only_what_changed", function()
    game({ people = { [2] = 3, [3] = 4 }, config = function(c) c.RewriteEvery = 1000 end })
    local before = world.calls
    kit.pass(20000)
    eq(world.calls, before)
    world.people[2] = 90
    kit.pass(250)
    eq({ world.calls - before, world.targets[1].channels }, { 1, { [11] = true, [13] = true } })
end)

test("puts_back_what_the_voice_server_lost", function()
    game({ people = { [2] = 3 } })
    world.targets[1].channels = {}
    kit.pass(2300)
    eq(world.targets[1].channels, { [11] = true, [12] = true })
end)

test("a_new_connection_starts_again_and_keeps_the_range_of_a_script", function()
    game({ people = { [2] = 3 } })
    kit.call(PMA, "overrideProximityRange", 1.0, true)
    call(7, { 1, 40 })
    kit.fire("mumbleDisconnected", "x")
    world.sits, world.targets[1], world.volume, world.effect, world.reach = nil, { channels = {}, players = {} }, {}, {}, 0
    kit.fire("mumbleConnected", "x", true)
    kit.pass(250)
    eq({ world.sits, world.reach, world.volume[40], world.effect[40] }, { 11, 1.0, 0.6, 22 })
    eq(world.targets[1].channels, { [11] = true, [50] = true })
end)

test("a_change_of_the_number_moves_the_player", function()
    game()
    LocalPlayer.state:set("assignedChannel", 99, true)
    kit.pass(300)
    eq({ world.sits, world.targets[1].channels }, { 99, { [99] = true } })
end)

test("the_range_key_goes_round_and_others_can_read_it", function()
    game()
    eq(world.keys.cycleproximity, "Z")
    kit.command("cycleproximity")
    eq({ kit.state(1).proximity, world.reach }, { { index = 3, distance = 6.0, mode = "Shouting" }, 6.0 })
    kit.command("cycleproximity")
    eq({ kit.state(1).proximity.mode, heard("pma-voice:setTalkingMode") }, { "Whisper", { { 3 }, { 1 } } })
    kit.call(PMA, "setAllowProximityCycleState", true)
    kit.command("cycleproximity")
    eq(kit.state(1).proximity.mode, "Whisper")
    local modes
    TriggerEvent("pma-voice:settingsCallback", function(cfg) modes = cfg.voiceModes end)
    eq(modes[2], { 3.0, "Normal" })
end)

test("the_range_has_no_key_when_it_is_off", function()
    game({ config = function(c) c.Features.range = false end })
    eq(world.keys.cycleproximity, nil)
    kit.command("cycleproximity")
    eq(kit.state(1).proximity.mode, "Normal")
end)

test("old_ranges_and_keys_from_convars", function()
    game({ convars = { voice_useNativeAudio = "false", voice_defaultCycle = "F6" } })
    eq({ world.reach, world.keys.cycleproximity }, { 7.0, "F6" })
end)

test("everybody_on_the_radio_hears_while_the_key_is_held", function()
    game()
    radio(5, { 1, 2, 3 })
    kit.command("+radiotalk")
    kit.pass(50)
    eq({ world.targets[1].players, asked("pma-voice:setTalkingOnRadio"), kit.state(1).radioActive }, { { [2] = true, [3] = true }, { true }, true })
    eq(world.moves, "random@arrests/generic_radio_enter")
    kit.fire("raven_voice:change", 1, { 4 }, { 2 })
    eq(world.targets[1].players, { [3] = true, [4] = true })
    kit.command("-radiotalk")
    kit.pass(50)
    eq({ world.targets[1].players, asked("pma-voice:setTalkingOnRadio"), kit.state(1).radioActive }, { {}, { true, false }, false })
    eq(heard("pma-voice:radioActive"), { { true }, { false } })
end)

test("the_players_another_script_added_stay", function()
    game()
    MumbleAddVoiceTargetPlayerByServerId(1, 77)
    radio(5, { 1, 2 })
    kit.command("+radiotalk")
    kit.command("-radiotalk")
    kit.pass(5000)
    eq(world.targets[1].players, { [77] = true })
end)

test("no_radio_without_a_channel_dead_or_turned_off", function()
    game()
    kit.command("+radiotalk")
    radio(5, { 1, 2 })
    world.dead = true
    kit.command("+radiotalk")
    world.dead = false
    kit.call(PMA, "addRadioDisableBit", 2)
    kit.pass(10)
    kit.command("+radiotalk")
    eq(asked("pma-voice:setTalkingOnRadio"), {})
    kit.call(PMA, "addRadioDisableBit", 4)
    kit.call(PMA, "removeRadioDisableBit", 2)
    eq(kit.state(1).disableRadio, 4)
    kit.call(PMA, "removeRadioDisableBit", 4)
    kit.pass(10)
    kit.command("+radiotalk")
    kit.pass(10)
    world.dead = true
    kit.pass(300)
    eq(asked("pma-voice:setTalkingOnRadio"), { true, false })
end)

test("a_voice_on_the_radio_is_loud_and_sounds_like_one", function()
    game()
    radio(5, { 1, 2, 3 }, { 3 })
    eq({ world.volume, world.effect }, { { [3] = 0.6 }, { [3] = 21 } })
    talks(2, true)
    eq({ world.volume[2], world.effect[2] }, { 0.6, 21 })
    talks(2, false)
    eq({ world.volume[2], world.effect[2] }, { nil, 21 })
    kit.pass(300)
    eq(world.effect[2], nil)
    kit.fire("raven_voice:off", 1)
    kit.pass(300)
    eq({ world.volume, world.effect }, { {}, {} })
end)

test("the_radio_ends_and_the_call_goes_on", function()
    game()
    call(9, { 1, 2 })
    eq({ world.volume[2], world.effect[2], world.targets[1].channels }, { 0.6, 22, { [11] = true, [12] = true } })
    kit.command("vol", "call", "20")
    radio(5, { 1, 2 }, { 2 })
    eq({ world.volume[2], world.effect[2] }, { 0.6, 21 })
    talks(2, false)
    eq({ world.volume[2], world.effect[2] }, { 0.2, 22 })
    kit.fire("raven_voice:change", 2, {}, { 2 })
    kit.pass(300)
    eq({ world.volume, world.effect, world.targets[1].channels }, { {}, {}, { [11] = true } })
end)

test("a_radio_that_is_off_is_not_heard_and_comes_back_with_who_talks", function()
    game()
    radio(5, { 1, 2 }, { 2 })
    kit.call(PMA, "setVoiceProperty", "radioEnabled", false)
    eq({ world.volume, kit.shown().radio }, { {}, 0 })
    kit.call(PMA, "setVoiceProperty", "radioEnabled", true)
    eq({ world.volume[2], kit.shown().radio }, { 0.6, 5 })
end)

test("a_player_this_one_turned_off_stays_silent", function()
    game()
    radio(5, { 1, 2 })
    kit.call(PMA, "toggleMutePlayer", 2)
    talks(2, true)
    eq({ world.volume[2], kit.call(PMA, "isPlayerMuted", 2), kit.call(PMA, "getMutedPlayers") }, { 0.0, true, { [2] = true } })
    kit.call(PMA, "toggleMutePlayer", 2)
    eq({ world.volume[2], kit.call(PMA, "isPlayerMuted", 2) }, { 0.6, nil })
end)

test("the_old_events_still_come", function()
    game()
    radio(5, { 1, 2 }, { 2 })
    eq({ heard("pma-voice:syncRadioData")[1][1], heard("pma-voice:clSetPlayerRadio") }, { { [1] = false, [2] = true }, { { 5 } } })
    kit.fire("raven_voice:change", 1, { 3 }, { 2 })
    eq({ heard("pma-voice:addPlayerToRadio")[1][1], heard("pma-voice:removePlayerFromRadio")[1][1] }, { 3, 2 })
    kit.fire("raven_voice:off", 1)
    eq(heard("pma-voice:removePlayerFromRadio")[2][1], 1)
    call(8, { 1, 2 })
    local synced = kit.copy(heard("pma-voice:syncCallData")[1][1])
    kit.fire("raven_voice:change", 2, { 4 }, { 2 })
    kit.fire("raven_voice:off", 2)
    eq({ synced, heard("pma-voice:addPlayerToCall")[1][1], #heard("pma-voice:removePlayerFromCall") }, { { [1] = true, [2] = true }, 4, 2 })
end)

test("old_exports_ask_the_server", function()
    game()
    kit.call(PMA, "setRadioChannel", 5)
    kit.call(PMA, "addPlayerToRadio", "6")
    kit.call(PMA, "removePlayerFromRadio")
    kit.call("tokovoip_script", "removePlayerFromRadio", 3)
    kit.call(PMA, "SetCallChannel", 7)
    kit.call(PMA, "removePlayerFromCall")
    eq({ asked("pma-voice:setPlayerRadio"), asked("pma-voice:setPlayerCall") }, { { 5, 6, 0, 0 }, { 7, 0 } })
    eq(kit.call("raven_voice", "getRadioChannel"), 0)
end)

test("every_export_of_pma_voice_is_there", function()
    game()
    for _, name in ipairs({ "setRadioVolume", "getRadioVolume", "setCallVolume", "getCallVolume", "setMicClickOnVolume", "getMicClickOnVolume", "setMicClickOffVolume",
        "getMicClickOffVolume", "registerCustomSubmix", "setEffectSubmix", "isPlayerMuted", "getMutedPlayers", "toggleMutePlayer", "setVoiceProperty", "SetMumbleProperty",
        "SetTokoProperty", "overrideProximityCheck", "resetProximityCheck", "setListenerOverride", "setVoiceState", "addVoiceMode", "removeVoiceMode",
        "setAllowProximityCycleState", "overrideProximityRange", "clearProximityOverride", "setCallChannel", "SetCallChannel", "addPlayerToCall", "removePlayerFromCall",
        "setRadioChannel", "SetRadioChannel", "addPlayerToRadio", "removePlayerFromRadio", "toggleRadioAnim", "setDisableRadioAnim", "getRadioAnimState", "setRadioTalkAnim",
        "addRadioDisableBit", "removeRadioDisableBit" }) do
        eq(world.events["__cfx_export_pma-voice_" .. name] ~= nil, true, name)
    end
end)

test("volumes_stay_on_the_computer_when_the_player_sets_them", function()
    game()
    eq(kit.call(PMA, "getRadioVolume"), 60.0)
    kit.call(PMA, "setRadioVolume", 10)
    eq({ kit.call(PMA, "getRadioVolume"), kit.state(1).radio, next(world.kvp) }, { 10.0, 10.0 })
    kit.command("vol", "35")
    kit.command("vol", "clicks", "0")
    kit.command("vol", "loud")
    kit.command("vol", "call", "101")
    local kvp = world.kvp
    game({ kvp = kvp })
    eq({ kit.call(PMA, "getRadioVolume"), kit.call(PMA, "getCallVolume"), kit.call(PMA, "getMicClickOnVolume") }, { 35.0, 35.0, 0.0 })
    eq((pcall(kit.call, PMA, "setRadioVolume", "x")), false)
    eq((pcall(kit.call, "raven_voice", "keepVolume", "bass", 5)), false)
end)

test("a_volume_changes_who_is_heard_right_now", function()
    game()
    radio(5, { 1, 2 }, { 2 })
    kit.command("vol", "radio", "80")
    eq(world.volume[2], 0.8)
end)

test("the_own_microphone_goes_off_and_on", function()
    game()
    eq(world.keys.raven_voice_mute, "SEMICOLON")
    radio(5, { 1, 2 })
    kit.command("+radiotalk")
    kit.command("raven_voice_mute")
    kit.pass(10)
    eq({ world.target, world.targets[2], kit.shown().muted, asked("pma-voice:setTalkingOnRadio") }, { 2, { channels = {}, players = {} }, true, { true, false } })
    kit.command("+radiotalk")
    eq(#asked("pma-voice:setTalkingOnRadio"), 2)
    kit.fire("mumbleConnected", "x", true)
    kit.pass(10)
    eq(world.target, 2)
    kit.pass(1000)
    kit.command("raven_voice_mute")
    eq({ world.target, kit.shown().muted, kit.call("raven_voice", "isMuted") }, { 1, false, false })
    eq(heard("raven_voice:muted"), { { true }, { false } })
end)

test("a_hook_can_keep_the_microphone_on", function()
    game({ hooks = function(h) h.WillMute = function() return false end end })
    kit.command("raven_voice_mute")
    eq({ world.target, kit.call("raven_voice", "setMuted", true) }, { 1, false })
end)

test("muted_by_staff_stops_the_radio", function()
    game()
    radio(5, { 1, 2 })
    kit.fire("raven_voice:staffMute", true, 60)
    kit.command("+radiotalk")
    eq({ #asked("pma-voice:setTalkingOnRadio"), kit.shown().muted }, { 0, true })
    kit.fire("raven_voice:staffMute", false, 0)
    kit.command("+radiotalk")
    eq(#asked("pma-voice:setTalkingOnRadio"), 1)
end)

test("who_watches_somebody_hears_what_is_near_them_and_stops_for_players_who_left", function()
    game({ people = { [2] = 500, [3] = 600 } })
    eq(world.ears, { [11] = true })
    world.camera = 5
    kit.pass(250)
    eq(world.ears, { [11] = true, [12] = true, [13] = true })
    world.people[2] = nil
    kit.pass(250)
    eq(world.ears, { [11] = true, [13] = true })
    world.camera = nil
    kit.pass(250)
    eq(world.ears, { [11] = true })
    kit.call(PMA, "setListenerOverride", true)
    kit.pass(250)
    eq(world.ears[13], true)
end)

test("a_script_decides_who_is_near_and_gives_it_back_when_it_stops", function()
    game({ people = { [2] = 900, [3] = 1 } })
    world.caller = "some_house"
    kit.call(PMA, "overrideProximityCheck", function(player) return player == 2, 3.0 end)
    world.caller = nil
    kit.pass(250)
    eq(world.targets[1].channels, { [11] = true, [12] = true })
    kit.fire("onClientResourceStop", "some")
    kit.pass(250)
    eq(world.targets[1].channels, { [11] = true, [12] = true })
    kit.fire("onClientResourceStop", "some_house")
    kit.pass(250)
    eq(world.targets[1].channels, { [11] = true, [13] = true })
    kit.call(PMA, "overrideProximityCheck", function() error("gone") end)
    kit.pass(250)
    eq(world.targets[1].channels, { [11] = true, [13] = true })
end)

test("a_channel_of_a_script_holds_over_a_new_connection", function()
    game({ people = { [2] = 1 } })
    kit.call(PMA, "setVoiceState", "channel", 5)
    kit.pass(10)
    eq({ world.sits, world.targets[1].channels }, { 65540, { [65540] = true } })
    kit.fire("mumbleConnected", "x", true)
    kit.pass(300)
    eq({ world.sits, world.targets[1].channels }, { 65540, { [65540] = true } })
    kit.call(PMA, "setVoiceState", "proximity")
    kit.pass(300)
    eq({ world.sits, world.targets[1].channels }, { 11, { [11] = true, [12] = true } })
    eq((pcall(kit.call, PMA, "setVoiceState", "loud")), false)
end)

test("nobody_near_while_a_script_turned_it_off", function()
    game({ people = { [2] = 1 } })
    LocalPlayer.state:set("disableProximity", true, true)
    kit.pass(250)
    eq(world.targets[1].channels, {})
end)

test("a_sound_of_its_own_for_a_player", function()
    game()
    kit.call(PMA, "registerCustomSubmix", function() return { "mask", 40 } end)
    kit.state(2):set("submix", "mask", true)
    eq(world.effect[2], 40)
    radio(5, { 1, 2 }, { 2 })
    eq(world.effect[2], 21)
    talks(2, false)
    kit.pass(300)
    eq(world.effect[2], 40)
    kit.state(2):set("submix", nil, true)
    eq(world.effect[2], nil)
    kit.call(PMA, "setEffectSubmix", "radio", 55)
    talks(2, true)
    eq(world.effect[2], 55)
end)

test("the_clicks_can_be_turned_off_and_stay_so", function()
    game()
    radio(5, { 1, 2 })
    talks(2, true)
    local function clicks()
        local n = 0
        for _, message in ipairs(world.page) do if message.action == "click" then n = n + 1 end end
        return n
    end
    eq(clicks(), 1)
    kit.call(PMA, "setVoiceProperty", "micClicks", false)
    talks(2, false)
    eq(clicks(), 1)
    local kvp = world.kvp
    game({ kvp = kvp })
    radio(5, { 1, 2 })
    talks(2, true)
    eq(clicks(), 0)
end)

test("the_plate_goes_away_for_raven_hud_and_the_pause_menu", function()
    game()
    eq({ kit.shown().shown, kit.shown().hud, kit.shown().range }, { true, false, 2 })
    world.running.raven_hud = true
    kit.fire("onClientResourceStart", "raven_hud")
    kit.pass(300)
    eq(kit.shown().hud, true)
    world.paused = true
    kit.pass(600)
    eq(kit.shown().shown, false)
end)

test("the_page_hears_of_a_change_only", function()
    game({ people = { [2] = 1 } })
    local before = #world.page
    kit.pass(10000)
    eq(#world.page, before)
    world.talks = true
    kit.pass(400)
    eq({ #world.page - before, kit.shown().talking }, { 1, true })
end)

test("another_voice_server_from_a_convar", function()
    game()
    eq(world.address, nil)
    world.convars.voice_externalAddress, world.convars.voice_externalPort = "voice.example", "30200"
    world.convarChanged()
    kit.pass(300)
    eq(world.address, { "voice.example", 30200 })
end)

test("shooting_lets_go_of_the_radio_when_that_is_set", function()
    game({ config = function(c) c.StopWhenShooting = true end })
    radio(5, { 1, 2 })
    kit.command("+radiotalk")
    kit.pass(20)
    world.shoots = true
    kit.pass(20)
    eq(asked("pma-voice:setTalkingOnRadio"), { true, false })
end)

test("the_second_key_and_the_intent", function()
    game()
    kit.command("+secondary_ptt")
    kit.pass(20)
    kit.command("-secondary_ptt")
    kit.command("setvoiceintent", "music")
    kit.command("setvoiceintent", "nonsense")
    eq({ world.intent, kit.state(1).voiceIntent }, { "music", "music" })
end)
