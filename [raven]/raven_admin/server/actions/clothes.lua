local Core, A = AdminCore, AdminActions
local Staff = AdminStaff
local fail = Core.fail

function Core.clothes()
    if not Config.Clothes then
        return false
    end
    local ok, runs = pcall(Config.Clothes.running)
    return ok and runs == true
end

A.clothes = { perm = "clothes", run = function(ctx, p)
    if not Core.clothes() then
        return fail("clothes_off")
    end
    local target
    if p.license ~= nil then
        if not Staff.can(ctx.role, "clothes.copy") then
            return fail("denied")
        end
        local license, src, err = Core.reach(ctx, p.license, false)
        if not license then
            return fail(err)
        elseif not src then
            return fail("offline")
        end
        target = src
    end
    local ok, opened = pcall(Config.Clothes.open, ctx.src, target)
    if not ok then
        Console.error("clothes", "the menu could not be opened: %s", tostring(opened))
    end
    return ok and opened == true and { ok = true } or fail("clothes")
end }

--@ Whether a player has a permission here. With a target also whether they are ranked above them, themself is always fine
---@param playerId integer
---@param permission string
---@param target integer|nil Server ID of a player
---@return boolean
exports("can", function(playerId, permission, target)
    playerId = math.tointeger(tonumber(playerId))
    if not playerId or playerId < 1 or type(permission) ~= "string" then
        return false
    end
    local role = Staff.roleOf(playerId)
    if not role or not Staff.can(role, "panel") or not Staff.can(role, permission) then
        return false
    end
    if target == nil then
        return true
    end
    target = math.tointeger(tonumber(target))
    if not target or target < 1 then
        return false
    end
    return target == playerId or Staff.outranks(role, Staff.roleOf(target))
end)
