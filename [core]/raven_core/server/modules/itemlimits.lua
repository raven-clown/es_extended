local FILE <const> = "config/itemlimits.lua"

---@return boolean ok false keeps the limits already loaded
---@return string? err
function Core.ReloadItemLimits()
    local resource = GetCurrentResourceName()
    local code = LoadResourceFile(resource, FILE)

    if not code then
        return false, FILE .. " not found"
    end

    local env = setmetatable({ Config = {} }, { __index = _G })
    local chunk, err = load(code, ("@@%s/%s"):format(resource, FILE), "t", env)

    if not chunk then
        return false, err
    end

    local ok, runErr = pcall(chunk)

    if not ok then
        return false, tostring(runErr)
    end

    local limits = rawget(env.Config, "ItemLimits")

    if type(limits) ~= "table" then
        return false, "Config.ItemLimits is not a table"
    end

    Config.ItemLimits = limits
    return true
end

exports("getItemLimit", function(name)
    return ESX.GetItemLimit(name)
end)
