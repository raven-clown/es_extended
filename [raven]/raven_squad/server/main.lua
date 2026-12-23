local OWN <const> = GetCurrentResourceName()

local roster = Squads.roster
--@ Players whose client asked for the squads. Before that nothing is sent, their script may not run yet
local ready = {}
--@ Which look at the rules is the newest one of a player. A hook may wait, what an older look found out is thrown away
local turns, turn = {}, 0

local function online(playerId)
    playerId = math.tointeger(tonumber(playerId))
    return playerId and playerId > 0 and GetPlayerName(playerId) and playerId or nil
end

--@ Begins and ends what this player sees, after anything that could change it
local function look(playerId, person)
    if not ready[playerId] then
        return
    end
    local on = roster.squads("member", playerId)
    Squads.each(function(name, squad)
        local sees = on[name] and squad.seeEachOther
            or roster.has("viewer", name, playerId)
            or SquadBook.fits(squad.viewers, person, on)
        if sees then
            Squads.watch(name, playerId)
        else
            Squads.unwatch(name, playerId)
        end
    end)
end

---@param text string? the name on the map, not needed for a member who leaves
local function setMember(name, playerId, owner, on, text)
    if roster.set("member", name, playerId, owner, on) then
        Squads.name(name, playerId, on and text or nil)
        RavenHooks.run("OnMember", playerId, name, on)
    end
end

--@ Asks the rules again
local function refresh(playerId)
    turn = turn + 1
    local mine = turn
    turns[playerId] = mine
    local person = Config.FrameworkPerson(playerId)
    local on, any = {}, false
    for _, squad in ipairs(Squads.book.list) do
        local fits = SquadBook.fits(squad.members, person)
        if person then
            --@ A hook that fails puts nobody on a squad
            fits = RavenHooks.ask("IsMember", fits and not Config.Hooks.IsMember, playerId, squad.name, fits, person) == true
        end
        on[squad.name] = fits
        any = any or fits
    end
    local text = any and Squads.nameOf(playerId, person) or nil
    if turns[playerId] ~= mine then
        return
    end
    for _, squad in ipairs(Squads.book.list) do
        setMember(squad.name, playerId, OWN, on[squad.name], text)
    end
    look(playerId, person)
end

--@ The player left the server or went back to the character selection
local function leave(playerId)
    turns[playerId] = nil
    for name in pairs(roster.squads("member", playerId)) do
        Squads.name(name, playerId, nil)
        RavenHooks.run("OnMember", playerId, name, false)
    end
    roster.drop(playerId)
end

RegisterNetEvent("raven_squad:ready", function()
    local playerId = source
    if ready[playerId] then
        return
    end
    ready[playerId] = true
    refresh(playerId)
end)

AddEventHandler(Config.EventRoute.playerLoaded, function(playerId)
    refresh(playerId)
end)

for _, event in ipairs(Config.EventRoute.changed) do
    AddEventHandler(event, function(playerId)
        refresh(playerId)
    end)
end

AddEventHandler(Config.EventRoute.playerLogout, function(playerId)
    leave(playerId)
    look(playerId, nil)
end)

AddEventHandler("playerDropped", function()
    local playerId = source
    leave(playerId)
    Squads.each(function(name)
        Squads.unwatch(name, playerId, true)
    end)
    Look.forget(playerId)
    ready[playerId] = nil
end)

--@ For scripts. What one of them did ends when it stops

local function invoker()
    return GetInvokingResource() or OWN
end

local function change(list, name, playerId, on)
    --@ Read first, after a hook that waits nobody knows any more who asked.
    --@ The config keeps the owner OWN for itself, a console command of this resource is a script like any other
    local owner = "script:" .. invoker()
    local id = online(playerId)
    if not id or not Squads.find(name) then
        return false
    end
    local text = list == "member" and on and Squads.nameOf(id, Config.FrameworkPerson(id)) or nil
    if not online(id) or not Squads.find(name) then
        return false
    end
    if list == "member" then
        setMember(name, id, owner, on, text)
    else
        roster.set("viewer", name, id, owner, on)
    end
    look(id, Config.FrameworkPerson(id))
    return true
end

exports("addMember", function(name, playerId)
    return change("member", name, playerId, true)
end)

exports("removeMember", function(name, playerId)
    return change("member", name, playerId, false)
end)

exports("addViewer", function(name, playerId)
    return change("viewer", name, playerId, true)
end)

exports("removeViewer", function(name, playerId)
    return change("viewer", name, playerId, false)
end)

--@ options = { like = "team", label, color }. like is a squad of the config
exports("createSquad", function(name, options)
    if type(name) ~= "string" or name == "" or type(options) ~= "table" then
        return false
    end
    return Squads.create(name, options.like, options, invoker())
end)

local function remove(name)
    local members = roster.players("member", name)
    Squads.remove(name)
    for _, playerId in ipairs(members) do
        RavenHooks.run("OnMember", playerId, name, false)
        look(playerId, Config.FrameworkPerson(playerId))
    end
end

--@ Only squads that createSquad made
exports("removeSquad", function(name)
    local squad = Squads.find(name)
    if not squad or Squads.book.byName[name] then
        return false
    end
    remove(name)
    return true
end)

exports("getMembers", function(name)
    return roster.players("member", name)
end)

exports("getSquads", function(playerId)
    local out = {}
    for name in pairs(roster.squads("member", math.tointeger(tonumber(playerId)) or 0)) do
        out[#out + 1] = name
    end
    table.sort(out)
    return out
end)

exports("isMember", function(name, playerId)
    return roster.has("member", name, math.tointeger(tonumber(playerId)) or 0)
end)

--@ For the hook IsMember, after something it asks about changed
exports("refresh", function(playerId)
    local id = online(playerId)
    if not id then
        return false
    end
    refresh(id)
    return true
end)

AddEventHandler("onResourceStop", function(resource)
    if resource == OWN then
        return
    end
    local gone = {}
    Squads.each(function(name, _, owner)
        if owner == resource then
            gone[#gone + 1] = name
        end
    end)
    for _, name in ipairs(gone) do
        remove(name)
    end
    local touched = {}
    for _, entry in ipairs(roster.of("script:" .. resource)) do
        if entry.list == "member" then
            setMember(entry.squad, entry.playerId, "script:" .. resource, false)
        else
            roster.set("viewer", entry.squad, entry.playerId, "script:" .. resource, false)
        end
        touched[entry.playerId] = true
    end
    for playerId in pairs(touched) do
        look(playerId, Config.FrameworkPerson(playerId))
    end
end)

--@ Names change while someone plays, a script can give them another one
if tonumber(Config.NameSeconds) then
    CreateThread(function()
        while true do
            Wait(math.max(5, tonumber(Config.NameSeconds)) * 1000)
            local names, asked = {}, 0
            Squads.each(function(name, squad)
                if squad.showName then
                    names[#names + 1] = name
                end
            end)
            for _, name in ipairs(names) do
                for _, playerId in ipairs(roster.players("member", name)) do
                    local text = online(playerId) and Squads.nameOf(playerId, Config.FrameworkPerson(playerId))
                    if text and roster.has("member", name, playerId) then
                        Squads.name(name, playerId, text)
                    end
                    asked = asked + 1
                    if asked % 50 == 0 then
                        Wait(0)
                    end
                end
            end
        end
    end)
end

--@ Everyone who is here already, after a restart of this resource
for _, playerId in ipairs(GetPlayers()) do
    CreateThread(function()
        refresh(tonumber(playerId))
    end)
end

Console.loaded(#Squads.book.list, "squads")
