local games = RavenGames.new(Config)
local OWN <const> = GetCurrentResourceName()
--@ For a slow connection, on top of the time the game may take
local GRACE_MS <const> = 10000
--@ A game that could not start is told at once. Later than this it counts as lost
local START_MS <const> = 5000

local serial = 0
local playing = {}

local function finish(player, won, stats)
    local mine = playing[player]
    if not mine then
        return
    end
    playing[player] = nil
    if stats then
        stats.time = GetGameTimer() - mine.began
        RavenHooks.run("OnOver", player, mine.note, won, stats)
    end
    mine.result:resolve({ won, stats })
end

local function stopped()
    return { reason = "stopped", perfect = 0, misses = 0 }
end

local function whole(value, most)
    value = math.tointeger(tonumber(value))
    return value and math.min(most, math.max(0, value)) or 0
end

--@ Waits until the game is over. true when it was won, false when it was lost, nil when it could not start or this resource stopped.
--@ The second value is { reason, perfect, misses, time }. The player's game answers, but never sooner than it can be won
local function start(player, name, options)
    --@ Only known until something waits
    local owner = GetInvokingResource()
    player = math.tointeger(tonumber(player))
    if not player or player < 1 or not GetPlayerName(player) then
        return nil
    end
    local picked = games.pick(name)
    local note = picked and games.read(picked, options)
    if not note then
        Console.warning("games", "%s asked for the game %s, which is %s", owner or OWN, type(name) == "table" and json.encode(name) or tostring(name),
            games.off(name) and "switched off" or "not in the config")
        return nil
    end
    if playing[player] or not RavenHooks.allow("WillStart", player, note) or playing[player] or not GetPlayerName(player) then
        return nil
    end

    serial = serial + 1
    local id = serial
    local mine = { id = id, note = note, owner = owner, began = GetGameTimer(), result = promise.new() }
    playing[player] = mine
    TriggerClientEvent("raven_minigames:start", player, id, games.pack(picked, options))
    SetTimeout(games.longest(note) + GRACE_MS, function()
        if playing[player] == mine then
            TriggerClientEvent("raven_minigames:stop", player, id)
            finish(player, false, { reason = "time", perfect = 0, misses = 0 })
        end
    end)
    local answer = Citizen.Await(mine.result)
    return answer[1], answer[2]
end
exports("start", start)

--@ The arguments older scripts use, with the player in front
exports("Minigame", function(player, name, options)
    return (start(player, name, games.old(options))) or false
end)

local function stop(player)
    player = math.tointeger(tonumber(player))
    local mine = player and playing[player]
    if not mine then
        return false
    end
    TriggerClientEvent("raven_minigames:stop", player, mine.id)
    finish(player, false, stopped())
    return true
end
exports("stop", stop)

exports("isPlaying", function(player)
    return playing[math.tointeger(tonumber(player)) or 0] ~= nil
end)

--@ A config from before has no FrameworkFlag
local function suspect(playerId, text)
    if Config.FrameworkFlag and Config.FrameworkFlag(playerId, text) then
        return true
    end
    Console.cheat("games", "%s (id %s) %s", GetPlayerName(playerId), playerId, text)
    return false
end

RegisterNetEvent("raven_minigames:over", function(id, place, perfect, misses)
    local player = source
    local mine = playing[player]
    if not mine or mine.id ~= id then
        return
    end
    local ms = GetGameTimer() - mine.began
    if place == nil and ms <= START_MS then
        return finish(player, nil)
    end
    local reason = games.reasons[place] or "stopped"
    local note = mine.note
    local stats = { reason = reason, perfect = whole(perfect, note.rounds), misses = whole(misses, note.misses + 1) }
    if reason == "won" then
        local fastest, flagged = games.fastest(note), false
        if stats.misses > note.misses then
            stats.reason = "refused"
            flagged = suspect(player, ("won %s with more mistakes than it allows and counts as lost"):format(note.name))
        elseif ms < fastest then
            stats.reason = "refused"
            flagged = suspect(player, ("won %s in %s, it takes at least %s and counts as lost"):format(note.name, Console.time(ms), Console.time(fastest)))
        end
        if stats.reason == "refused" then
            if Config.Log then
                Config.Log(player, ("%s won in %d ms with %d mistakes, it takes at least %d ms and allows %d"):format(note.name, ms, stats.misses, math.ceil(fastest), note.misses),
                    { game = note.name, ms = ms, fastest = fastest, misses = stats.misses, allowed = note.misses }, flagged)
            end
            RavenHooks.run("OnRefused", player, note, ms, fastest)
        end
    end
    finish(player, stats.reason == "won", stats)
end)

AddEventHandler("playerDropped", function()
    finish(source, false, stopped())
end)

--@ Whoever waits for a game would wait forever, and nobody waits for the games of a script that is gone
AddEventHandler("onResourceStop", function(resource)
    local list = {}
    for player, mine in pairs(playing) do
        if resource == OWN or resource == mine.owner then
            list[#list + 1] = player
        end
    end
    for i = 1, #list do
        --@ Nobody loses because the server restarts the games
        if resource == OWN then
            finish(list[i], nil)
        else
            stop(list[i])
        end
    end
end)

for _, line in ipairs(games.problems()) do
    Console.warning("config", "%s", line)
end
local count, presets = games.count()
Console.loaded(count, "games")
Console.loaded(presets, "presets")
