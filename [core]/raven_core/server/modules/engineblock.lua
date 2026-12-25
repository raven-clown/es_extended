local settings <const> = Config.AntiCheat or {}
local list <const> = (settings.Events or {}).EngineBlock

if settings.Enabled == false or type(list) ~= "table" then
    return
end

local BLOCK <const>, UNBLOCK <const> = "block_net_game_event", "unblock_net_game_event"

local function names(text)
    local set = {}

    for name in text:gmatch("%S+") do
        set[name] = true
    end

    return set
end

--@ Without these players do not see each other, or hits, cars and doors stop working
local NEEDED <const> = names([[
    OBJECT_ID_FREED_EVENT OBJECT_ID_REQUEST_EVENT ARRAY_DATA_VERIFY_EVENT SCRIPT_ARRAY_DATA_VERIFY_EVENT REQUEST_CONTROL_EVENT
    GIVE_CONTROL_EVENT WEAPON_DAMAGE_EVENT RESPAWN_PLAYER_PED_EVENT VEHICLE_COMPONENT_CONTROL_EVENT
]])

--@ The core looks at each of these on its own. Blocked here, the check never sees them and reports nobody
local CHECKED <const> = names([[
    GIVE_WEAPON_EVENT REMOVE_WEAPON_EVENT REMOVE_ALL_WEAPONS_EVENT FIRE_EVENT EXPLOSION_EVENT START_PROJECTILE_EVENT
    NETWORK_CLEAR_PED_TASKS_EVENT NETWORK_PTFX_EVENT
]])

--@ The server takes any name without a word, so a typing mistake is only found here
local KNOWN <const> = names([[
    REQUEST_PICKUP_EVENT REQUEST_MAP_PICKUP_EVENT GAME_CLOCK_EVENT GAME_WEATHER_EVENT UPDATE_PROJECTILE_TARGET_EVENT
    REMOVE_PROJECTILE_ENTITY_EVENT BREAK_PROJECTILE_TARGET_LOCK_EVENT ALTER_WANTED_LEVEL_EVENT CHANGE_RADIO_STATION_EVENT
    RAGDOLL_REQUEST_EVENT PLAYER_TAUNT_EVENT PLAYER_CARD_STAT_EVENT DOOR_BREAK_EVENT SCRIPTED_GAME_EVENT REMOTE_SCRIPT_INFO_EVENT
    REMOTE_SCRIPT_LEAVE_EVENT MARK_AS_NO_LONGER_NEEDED_EVENT CONVERT_TO_SCRIPT_ENTITY_EVENT SCRIPT_WORLD_STATE_EVENT CLEAR_AREA_EVENT
    CLEAR_RECTANGLE_AREA_EVENT NETWORK_REQUEST_SYNCED_SCENE_EVENT NETWORK_START_SYNCED_SCENE_EVENT NETWORK_STOP_SYNCED_SCENE_EVENT
    NETWORK_UPDATE_SYNCED_SCENE_EVENT INCIDENT_ENTITY_EVENT GIVE_PED_SCRIPTED_TASK_EVENT GIVE_PED_SEQUENCE_TASK_EVENT
    NETWORK_START_PED_ARREST_EVENT NETWORK_START_PED_UNCUFF_EVENT NETWORK_SOUND_CAR_HORN_EVENT NETWORK_ENTITY_AREA_STATUS_EVENT
    NETWORK_GARAGE_OCCUPIED_STATUS_EVENT PED_CONVERSATION_LINE_EVENT SCRIPT_ENTITY_STATE_CHANGE_EVENT NETWORK_PLAY_SOUND_EVENT
    NETWORK_STOP_SOUND_EVENT NETWORK_PLAY_AIRDEFENSE_FIRE_EVENT NETWORK_BANK_REQUEST_EVENT REQUEST_DOOR_EVENT NETWORK_TRAIN_REPORT_EVENT
    NETWORK_TRAIN_REQUEST_EVENT NETWORK_INCREMENT_STAT_EVENT MODIFY_PTFX_WORD_STATE_DATA_SCRIPTED_EVOLVE_EVENT
    REQUEST_PHONE_EXPLOSION_EVENT REQUEST_DETACHMENT_EVENT KICK_VOTES_EVENT GIVE_PICKUP_REWARDS_EVENT NETWORK_CRC_HASH_CHECK_EVENT
    BLOW_UP_VEHICLE_EVENT NETWORK_RESPONDED_TO_THREAT_EVENT VOICE_DRIVEN_MOUTH_MOVEMENT_FINISHED_EVENT PICKUP_DESTROYED_EVENT
    UPDATE_PLAYER_SCARS_EVENT NETWORK_CHECK_EXE_SIZE_EVENT NETWORK_PED_SEEN_DEAD_PED_EVENT REMOVE_STICKY_BOMB_EVENT
    NETWORK_CHECK_CODE_CRCS_EVENT INFORM_SILENCED_GUNSHOT_EVENT PED_PLAY_PAIN_EVENT CACHE_PLAYER_HEAD_BLEND_DATA_EVENT
    REMOVE_PED_FROM_PEDGROUP_EVENT REPORT_MYSELF_EVENT REPORT_CASH_SPAWN_EVENT ACTIVATE_VEHICLE_SPECIAL_ABILITY_EVENT
]])

local wanted = {}

for name, on in pairs(list) do
    if type(name) ~= "string" then
        Console.error("anticheat", "Events.EngineBlock takes NAME = true, %s is not blocked", tostring(on))
    elseif on then
        name = name:upper()

        if NEEDED[name] then
            Console.error("anticheat", "Events.EngineBlock: %s is not blocked, the game does not work without it", name)
        elseif not CHECKED[name] and not KNOWN[name] then
            Console.error("anticheat", "Events.EngineBlock: %s is no event of the game, look for a typing mistake", name)
        else
            if CHECKED[name] then
                Console.warning("anticheat", "Events.EngineBlock: %s never reaches the check of the core now, so it reports nobody", name)
            end

            wanted[#wanted + 1] = name
        end
    end
end

if #wanted == 0 then
    return
end

table.sort(wanted)

local principal <const> = "resource." .. GetCurrentResourceName()

local function may(command)
    return IsPrincipalAceAllowed(principal, "command." .. command)
end

if not may(BLOCK) then
    Console.error("anticheat", "Events.EngineBlock needs this line in server.cfg: add_ace %s command.%s allow", principal, BLOCK)
    return
end

for i = 1, #wanted do
    ExecuteCommand(("%s %s"):format(BLOCK, wanted[i]))
end

--@ The server keeps the list until it closes. Taken off here, a name removed from the config works again after a restart of the core
AddEventHandler("onResourceStop", function(name)
    if name ~= GetCurrentResourceName() or not may(UNBLOCK) then
        return
    end

    for i = 1, #wanted do
        ExecuteCommand(("%s %s"):format(UNBLOCK, wanted[i]))
    end
end)
