local settings = Config.AntiCheat or {}
local banResource <const> = settings.BanResource or "raven_admin"
local kickMessage <const> = settings.KickMessage or "Disconnected by the server protection system"

--@ New since 3.11.0. They only write to the log until Actions names them, also in a config from before
local LOG_ONLY <const> = {
    crafting = true, gameshop = true, minigames = true, optimize = true, stealjobs = true, guardDevtools = true,
}

local function clean(playerId, name)
    local count = Core.Leftovers and Core.Leftovers.clear(playerId) or 0

    if count > 0 then
        Console.cheat("action", "%d entities that %s (id %s) created were deleted", count, name, playerId)
    end
end

local function kick(playerId)
    clean(playerId, GetPlayerName(playerId))
    DropPlayer(tostring(playerId), kickMessage)
end

---Hands the player to the ban resource (raven_admin by default). Without it the player is kicked and the console says why
---@param playerId number
---@param reason string
---@param detail? string
---@return boolean banned false when the player was kicked instead
function Core.Ban(playerId, reason, detail)
    local why = "is not started"
    local name <const> = GetPlayerName(playerId)

    if GetResourceState(banResource) == "started" then
        local ok, accepted, refused = pcall(function()
            return exports[banResource]:autoBan(playerId, reason, detail)
        end)

        if ok and accepted then
            Console.cheat("action", "%s (id %s) was handed to %s for a ban, %s", name, playerId, banResource, reason)
            clean(playerId, name)
            return true
        end

        why = ok and ("refused (%s)"):format(tostring(refused or "no reason")) or ("failed (%s)"):format(tostring(accepted))
    end

    Console.cheat("action", "%s (id %s) was kicked for %s and not banned, %s %s", name, playerId, reason, banResource, why)
    kick(playerId)
    return false
end

AddEventHandler("esx:playerFlagged", function(playerId, reason, detail, override)
    if ESX.DiscordLogFields then
        ESX.DiscordLogFields("AntiCheat", ("Flag: %s"):format(reason), "red", {
            { name = "Detail", value = detail or "-" },
        }, playerId)
    end

    if settings.Enabled == false then
        return
    end

    local action = override or (settings.Actions and settings.Actions[reason]) or (LOG_ONLY[reason] and "log") or settings.Action

    if action == "kick" then
        Console.cheat("action", "%s (id %s) was kicked for %s", GetPlayerName(playerId), playerId, reason)
        kick(playerId)
    elseif action == "ban" then
        Core.Ban(playerId, reason, detail)
    end
end)
