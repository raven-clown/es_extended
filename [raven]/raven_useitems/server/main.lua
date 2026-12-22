local Session, Effects = UseSession, UseEffects

local GRACE <const> = tonumber(Config.Grace) or 400
local LATE <const> = tonumber(Config.Late) or 10000
local GAP <const> = tonumber(Config.Gap) or 500

local sessions = {}
local recent = {}
local waiting = {}

local function refuse(src, token, reason)
    TriggerClientEvent("raven_useitems:refused", src, token, Config.FrameworkMessage(reason, "error"))
end

local function log(ctx, name)
    local category = Config.LogCategory
    if type(category) ~= "string" or category == "" or GetResourceState("raven_logs") ~= "started" then
        return
    end
    local message = name
    if ctx.revive then
        message = ("%s on %d players"):format(name, #ctx.revive)
    end
    pcall(function()
        exports.raven_logs:log({
            category = category,
            event = "useitems:" .. name,
            title = "Item used",
            message = message,
            actor = ctx.src,
            target = ctx.def.target == "dead_player" and ctx.target or nil,
        })
    end)
end

local function finish(src, token)
    if waiting[src] == token then
        waiting[src] = nil
    end
    local s, why = Session.close(sessions, src, token, GetGameTimer(), GRACE, LATE)
    if not s then
        return refuse(src, token, why == "none" and "failed" or why)
    end
    if RavenHooks.blocks("ItemGuarded", src) then
        return refuse(src, token, "guarded")
    end
    local def = Config.Items[s.name]
    local player = Config.FrameworkPlayer(src)
    if not def or not player then
        return refuse(src, token, "failed")
    end
    local reason, ctx = Effects.check(player, src, s.name, def, s.target, s.from)
    if reason then
        return refuse(src, token, reason)
    end
    local consume = def.consume ~= false
    if consume and not player.removeItem(s.name, 1, "Used") then
        return refuse(src, token, "no_item")
    end
    if not Effects.apply(ctx) then
        if consume then
            player.addItem(s.name, 1, "Refund: use failed", true)
        end
        return refuse(src, token, ctx.why or "failed")
    end
    TriggerClientEvent("raven_useitems:done", src, token)
    log(ctx, s.name)
    RavenHooks.run("OnUse", src, s.name, def, ctx.target or ctx.revive)
end

RegisterNetEvent("raven_useitems:begin", function(name, token, target)
    local src = source
    local def
    def, token = Session.request(Config.Items, name, token)
    if not token then
        return
    end
    if RavenHooks.blocks("ItemGuarded", src) then
        return refuse(src, token, "guarded")
    end
    if not def then
        return refuse(src, token, "failed")
    end
    if Session.limited(recent, src, GetGameTimer(), GAP) then
        return refuse(src, token, "slow")
    end
    if Session.busy(sessions, src, GetGameTimer(), LATE) then
        return refuse(src, token, "busy")
    end
    local player = Config.FrameworkPlayer(src)
    if not player then
        return refuse(src, token, "failed")
    end
    local reason, ctx = Effects.check(player, src, name, def, target, nil)
    if reason then
        return refuse(src, token, reason)
    end
    --@ The player counts from the key press, so the time the hook takes is part of the use
    local at = GetGameTimer()
    waiting[src] = token
    local may, refusal = RavenHooks.allow("WillUse", src, name, def, ctx.target or ctx.revive)
    --@ The hook may have waited: cancelled, replaced by another use, or the player left
    if waiting[src] ~= token then
        return
    end
    waiting[src] = nil
    if not may then
        return refuse(src, token, refusal or "failed")
    end
    local s, why = Session.open(sessions, src, name, def, token, at, { target = ctx.target or ctx.revive, from = ctx.coords }, LATE)
    if not s then
        return refuse(src, token, why)
    end
    if s.duration == 0 then
        finish(src, token)
    end
end)

RegisterNetEvent("raven_useitems:finish", function(token)
    local src = source
    token = math.tointeger(token)
    if token then
        finish(src, token)
    end
end)

RegisterNetEvent("raven_useitems:cancel", function(token)
    local src = source
    token = math.tointeger(token)
    if token then
        if waiting[src] == token then
            waiting[src] = nil
        end
        Session.cancel(sessions, src, token)
    end
end)

AddEventHandler("playerDropped", function()
    local src = source
    sessions[src] = nil
    recent[src] = nil
    waiting[src] = nil
end)

CreateThread(function()
    while true do
        Wait(60000)
        Session.sweep(sessions, GetGameTimer(), LATE)
    end
end)

local itemCount = 0
for name in pairs(Config.Items) do
    itemCount = itemCount + 1
    Config.FrameworkUsable(name, function(playerId)
        TriggerClientEvent("raven_useitems:use", playerId, name)
    end)
end
Console.loaded(itemCount, "items to use")

exports("isUsing", function(playerId)
    local s = sessions[tonumber(playerId)]
    return s and s.name or nil
end)

exports("cancel", function(playerId)
    playerId = tonumber(playerId)
    local s = playerId and sessions[playerId]
    if not s and playerId and waiting[playerId] then
        local token = waiting[playerId]
        waiting[playerId] = nil
        refuse(playerId, token, "cancelled")
        return true
    end
    if not s then
        return false
    end
    Session.cancel(sessions, playerId)
    refuse(playerId, s.token, "cancelled")
    return true
end)
