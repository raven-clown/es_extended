AdminAutoBan = {}
local AutoBan = AdminAutoBan

local settings = Config.AutoBan or {}
local callers = {}
for _, name in ipairs(settings.Resources or { "raven_core" }) do
    callers[name] = true
end

local by <const> = settings.By or "Anticheat"
local hours <const> = tonumber(settings.Hours) or 0
local kickMessage <const> = settings.KickMessage or "Disconnected by the server protection system"
local ctx <const> = { src = 0, license = "system", name = by }
local pending = {}

local function kick(src)
    DropPlayer(tostring(src), kickMessage)
end

local function write(src, license, text, name)
    local role = AdminStaff.roleOfIds(GetPlayerIdentifiers(src))
    if role then
        Console.cheat("bans", "%s (id %s) is staff and was not banned, %s", name, src, text)
        AdminCore.log(ctx, "autoban_skipped", "Auto ban skipped for staff", text, src)
        return
    end
    if not AdminStore.ready then
        Console.cheat("bans", "%s (id %s) was only kicked, the database is not ready, %s", name, src, text)
        AdminCore.log(ctx, "autoban_failed", "Auto ban became a kick", text .. " (database not ready)", src)
        return kick(src)
    end
    local seconds = hours > 0 and math.floor(hours * 3600) or nil
    local ok, id = pcall(AdminBans.create, license, text, seconds, { name = by })
    if not ok or not id then
        Console.cheat("bans", "%s (id %s) was only kicked, the ban could not be written, %s: %s", name, src, text, ok and "the database gave no answer" or tostring(id))
        AdminCore.log(ctx, "autoban_failed", "Auto ban became a kick", text, src)
        return kick(src)
    end
    Console.cheat("bans", "%s (id %s) was banned, %s, ban #%s, %s", name, src, seconds and ("%d hours"):format(seconds // 3600) or "permanent", id, text)
    AdminCore.log(ctx, "autoban", "Auto ban", text, license, {
        { name = "Ban", value = "#" .. id, inline = true },
        { name = "Length", value = seconds and ("%d hours"):format(seconds // 3600) or "permanent", inline = true },
    })
end

---@param src number
---@param reason string
---@param detail? string
---@return boolean accepted
---@return string? refused 'denied' | 'off' | 'offline' | 'license'
function AutoBan.request(src, reason, detail)
    if not callers[GetInvokingResource() or ""] then
        return false, "denied"
    end
    if settings.Enabled == false then
        return false, "off"
    end
    src = tonumber(src)
    if not src or not GetPlayerName(src) then
        return false, "offline"
    end
    local license = GetPlayerIdentifierByType(src, "license")
    if not license then
        return false, "license"
    end
    if pending[src] then
        return true
    end
    pending[src] = true
    local text = ("%s: %s"):format(by, tostring(reason))
    if detail ~= nil then
        text = ("%s (%s)"):format(text, tostring(detail))
    end
    text = text:sub(1, 250)
    local name = GetPlayerName(src)
    CreateThread(function()
        local ok, err = pcall(write, src, license, text, name)
        if not ok then
            Console.error("bans", "the ban of %s (id %s) stopped with an error and the player was kicked: %s", name, src, tostring(err))
            kick(src)
        end
    end)
    return true
end

AddEventHandler("playerDropped", function()
    pending[source] = nil
end)

exports("autoBan", AutoBan.request)
