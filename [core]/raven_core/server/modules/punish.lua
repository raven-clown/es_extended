local settings = Config.AntiCheat or {}
local banResource <const> = settings.BanResource or "raven_admin"
local kickMessage <const> = settings.KickMessage or "Disconnected by the server protection system"

local function kick(playerId)
    DropPlayer(tostring(playerId), kickMessage)
end

---Hands the player to the ban resource (raven_admin by default). Without it the player is kicked and the console says why
---@param playerId number
---@param reason string
---@param detail? string
---@return boolean banned false when the player was kicked instead
function Core.Ban(playerId, reason, detail)
    local why = "is not started"

    if GetResourceState(banResource) == "started" then
        local ok, accepted, refused = pcall(function()
            return exports[banResource]:autoBan(playerId, reason, detail)
        end)

        if ok and accepted then
            return true
        end

        why = ok and ("refused (%s)"):format(tostring(refused or "no reason")) or ("failed (%s)"):format(tostring(accepted))
    end

    print(("[^3raven_core^7] ban of player ^5%s^7 for ^5%s^7 became a kick, %s %s"):format(playerId, reason, banResource, why))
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

    local action = override or (settings.Actions and settings.Actions[reason]) or settings.Action

    if action == "kick" then
        kick(playerId)
    elseif action == "ban" then
        Core.Ban(playerId, reason, detail)
    end
end)
