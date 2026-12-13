Core = { playersByIdentifier = {} }
local now = 1000
local waited = 0
GetGameTimer = function() return now end
Wait = function(ms)
    waited = waited + 1
    now = now + ms
end
local exported = {}
exports = function(name, fn) exported[name] = fn end

load_module("[core]/es_extended/server/modules/charhold.lua")

test("a_character_that_is_not_in_game_can_be_held_once", function()
    local token = Core.HoldCharacter("char1:abc", 5000)
    eq(type(token), "number")
    eq(Core.HoldCharacter("char1:abc", 5000), "busy")
    eq(Core.ReleaseCharacter("char1:abc", token), true)
    local again = Core.HoldCharacter("char1:abc", 5000)
    eq(type(again), "number")
    eq(again ~= token, true)
    Core.ReleaseCharacter("char1:abc", again)
end)

test("only_the_owner_of_a_hold_can_release_it", function()
    local a = Core.HoldCharacter("char7:abc", 1000)
    eq(Core.ReleaseCharacter("char7:abc", a + 1), false)
    eq(Core.ReleaseCharacter("char7:abc", nil), false)
    eq(Core.HoldCharacter("char7:abc"), "busy")
    now = now + 1001
    local b = Core.HoldCharacter("char7:abc", 5000)
    eq(type(b), "number")
    eq(Core.ReleaseCharacter("char7:abc", a), false)
    eq(Core.HoldCharacter("char7:abc"), "busy")
    eq(Core.ReleaseCharacter("char7:abc", b), true)
end)

test("a_hold_is_renewed_by_its_owner_and_not_after_it_ran_out", function()
    local a = Core.HoldCharacter("char8:abc", 1000)
    now = now + 900
    eq(Core.RenewCharacter("char8:abc", a, 1000), true)
    now = now + 900
    eq(Core.HoldCharacter("char8:abc"), "busy")
    eq(Core.RenewCharacter("char8:abc", a + 1, 1000), false)
    now = now + 200
    eq(Core.RenewCharacter("char8:abc", a, 1000), false)
    eq(Core.ReleaseCharacter("char8:abc", a), false)
end)

test("a_character_in_game_or_loading_is_not_held", function()
    Core.playersByIdentifier["char2:abc"] = {}
    eq(Core.HoldCharacter("char2:abc"), "online")
    Core.playersByIdentifier["char2:abc"] = nil
    Core.BeginCharacterLoad("char3:abc")
    eq(Core.HoldCharacter("char3:abc"), "loading")
    Core.EndCharacterLoad("char3:abc")
    local token = Core.HoldCharacter("char3:abc")
    eq(type(token), "number")
    Core.ReleaseCharacter("char3:abc", token)
    eq(Core.HoldCharacter(""), "bad")
    eq(Core.HoldCharacter(nil), "bad")
end)

test("a_login_waits_until_the_hold_is_released", function()
    local token = Core.HoldCharacter("char4:abc", 5000)
    local before = waited
    local release = Wait
    Wait = function(ms)
        release(ms)
        if waited - before == 3 then
            Core.ReleaseCharacter("char4:abc", token)
        end
    end
    Core.BeginCharacterLoad("char4:abc")
    Wait = release
    eq(waited - before, 3)
    eq(Core.HoldCharacter("char4:abc"), "loading")
    eq(Core.RenewCharacter("char4:abc", token, 1000), false)
    Core.EndCharacterLoad("char4:abc")
end)

test("a_forgotten_hold_runs_out_within_a_minute_and_a_stuck_load_goes_stale", function()
    local token = Core.HoldCharacter("char5:abc", 999999)
    local start = now
    Core.BeginCharacterLoad("char5:abc")
    eq(now - start <= 60050, true)
    eq(now - start >= 59950, true)
    eq(Core.HoldCharacter("char5:abc"), "loading")
    eq(Core.RenewCharacter("char5:abc", token, 1000), false)
    now = now + 61000
    local again = Core.HoldCharacter("char5:abc")
    eq(type(again), "number")
    Core.ReleaseCharacter("char5:abc", again)
end)

test("the_hold_is_exported_for_other_resources", function()
    local token = exported.holdCharacter("char6:abc", 1000)
    eq(type(token), "number")
    eq(exported.holdCharacter("char6:abc", 1000), "busy")
    eq(exported.renewCharacter("char6:abc", token, 1000), true)
    eq(exported.releaseCharacter("char6:abc", token), true)
    eq(type(exported.holdCharacter("char6:abc", 1000)), "number")
end)
