local settings = Config.AntiCheat or {}
local banResource <const> = settings.BanResource or "raven_admin"
local kickMessage <const> = settings.KickMessage or "Disconnected by the server protection system"

local BAN_MS <const> = 30000
--@ [playerId] = { at, name, ped } handed over for a ban. The ban resource writes it first and may leave staff alone
local handed = {}

local function clean(playerId, name, ped)
    local count = Core.Leftovers and Core.Leftovers.clear(playerId, ped) or 0

    if count > 0 then
        Console.cheat("action", "%d entities that %s (id %s) created were deleted", count, name, playerId)
    end
end

local function kick(playerId)
    clean(playerId, GetPlayerName(playerId))
    DropPlayer(tostring(playerId), kickMessage)
end

AddEventHandler("playerDropped", function()
    local playerId <const> = tonumber(source)
    local ban <const> = playerId and handed[playerId]

    if ban then
        handed[playerId] = nil

        if GetGameTimer() - ban.at < BAN_MS then
            clean(playerId, ban.name, ban.ped)
        end
    end
end)

---@return boolean busy the ban resource has the player and still writes the ban, a kick now would cut it short
function Core.IsBeingBanned(playerId)
    local ban <const> = handed[tonumber(playerId)]

    return ban ~= nil and GetGameTimer() - ban.at < BAN_MS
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
        --@ Before the call, it may drop the player at once
        handed[tonumber(playerId)] = { at = GetGameTimer(), name = name, ped = Core.Leftovers and GetPlayerPed(playerId) or nil }

        local ok, accepted, refused = pcall(function()
            return exports[banResource]:autoBan(playerId, reason, detail)
        end)

        if ok and accepted then
            Console.cheat("action", "%s (id %s) was handed to %s for a ban, %s", name, playerId, banResource, reason)
            return true
        end

        handed[tonumber(playerId)] = nil
        why = ok and ("refused (%s)"):format(tostring(refused or "no reason")) or ("failed (%s)"):format(tostring(accepted))
    end

    Console.cheat("action", "%s (id %s) was kicked for %s and not banned, %s %s", name, playerId, reason, banResource, why)
    kick(playerId)
    return false
end

AddEventHandler("esx:playerFlagged", function(playerId, reason, detail, override)
    if ESX.DiscordLogFields then
        local fields = { { name = "Detail", value = detail or "-" } }
        local rows <const> = Core.Trail and Core.Trail.get(playerId)

        --@ raven_logs keeps the rows as data, a plain Discord log only has its fields
        if rows and #rows > 0 and GetResourceState("raven_logs") ~= "started" then
            fields[2] = { name = "Before", value = Core.Trail.text(rows) }
        end

        ESX.DiscordLogFields("AntiCheat", ("Flag: %s"):format(reason), "red", fields, playerId, rows and { data = { trail = rows } } or nil)
    end

    if settings.Enabled == false then
        return
    end

    local action = override or (settings.Actions and settings.Actions[reason]) or settings.Action

    if action == "kick" then
        if Core.IsBeingBanned(playerId) then
            return
        end

        Console.cheat("action", "%s (id %s) was kicked for %s", GetPlayerName(playerId), playerId, reason)
        kick(playerId)
    elseif action == "ban" then
        Core.Ban(playerId, reason, detail)
    end
end)
