HudHiders = {}

--@ Who wants the HUD off the screen. It comes back when nobody is left

---@return table
function HudHiders.new()
    local owners, count = {}, 0
    local self = {}

    ---@return boolean
    function self.any()
        return count > 0
    end

    ---@param owner string The resource
    ---@param reason string|nil One resource can have several at once
    ---@param on boolean
    ---@return boolean changed The screen has to change
    function self.set(owner, reason, on)
        reason = reason or ""
        local mine = owners[owner]
        if on == (mine ~= nil and mine[reason] == true) then
            return false
        end
        local before = count
        if on then
            mine = mine or {}
            mine[reason] = true
            owners[owner] = mine
            count = count + 1
        else
            mine[reason] = nil
            if next(mine) == nil then
                owners[owner] = nil
            end
            count = count - 1
        end
        return (before > 0) ~= (count > 0)
    end

    ---@return boolean had
    function self.drop(owner)
        local mine = owners[owner]
        if not mine then
            return false
        end
        for _ in pairs(mine) do
            count = count - 1
        end
        owners[owner] = nil
        return true
    end

    return self
end

return HudHiders
