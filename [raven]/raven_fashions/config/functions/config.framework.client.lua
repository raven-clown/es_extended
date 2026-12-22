--@ The label of an item, or the value itself when it is not an item
function Config.FrameworkItemLabel(name)
    if type(name) ~= "string" then
        return name
    end
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    return ok and label or name
end
