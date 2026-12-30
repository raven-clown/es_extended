local rules = { item = {}, weapon = {} }
local owners = { item = {}, weapon = {} }
local STORE <const> = { none = true, personal = true, any = true }

local function key(kind, name)
    if kind == "weapon" then
        return string.upper(name)
    end
    return name
end

local function publish()
    GlobalState["esx:itemRules"] = rules
end

---@param kind "item"|"weapon"
---@param name string
---@param value { give?: boolean, drop?: boolean, store?: "none"|"personal"|"any" }|nil
---@return boolean
function ESX.SetItemRules(kind, name, value)
    if (kind ~= "item" and kind ~= "weapon") or type(name) ~= "string" or name == "" or #name > 64 then
        return false
    end
    if value ~= nil and (type(value) ~= "table" or (value.store ~= nil and not STORE[value.store])) then
        return false
    end

    local k = key(kind, name)
    if value == nil then
        rules[kind][k] = nil
        owners[kind][k] = nil
    else
        rules[kind][k] = {
            give = value.give ~= false,
            drop = value.drop ~= false,
            store = value.store or "any",
        }
        owners[kind][k] = GetInvokingResource() or GetCurrentResourceName()
    end

    publish()
    return true
end

---@return { give: boolean, drop: boolean, store: string }|nil
function ESX.GetItemRules(kind, name)
    local set = rules[kind]
    if not set or type(name) ~= "string" then
        return nil
    end
    local own = set[key(kind, name)]
    if own or kind ~= "item" then
        return own
    end

    --@ What holds for an item holds for every piece of it
    local item = ESX.Items and ESX.Items[name]
    return item and item.base and set[item.base] or nil
end

---@param action "give"|"drop"|"store"
---@param personal? boolean store target is the player's own personal storage
function ESX.ItemAllowed(kind, name, action, personal)
    local r = ESX.GetItemRules(kind, name)
    if not r then
        return true
    end
    if action == "store" then
        return r.store == "any" or (r.store == "personal" and personal == true)
    end
    return r[action] ~= false
end

---Removes every rule set by the calling resource. Rules stay when that resource stops,
---so a restart never opens a window where bound items can be given away.
---@return integer removed
function ESX.ClearItemRules()
    local resource = GetInvokingResource() or GetCurrentResourceName()
    local removed = 0
    for kind, list in pairs(owners) do
        for k, owner in pairs(list) do
            if owner == resource then
                list[k] = nil
                rules[kind][k] = nil
                removed = removed + 1
            end
        end
    end
    if removed > 0 then
        publish()
    end
    return removed
end

publish()

exports("setItemRules", ESX.SetItemRules)
exports("clearItemRules", ESX.ClearItemRules)
exports("getItemRules", ESX.GetItemRules)
exports("itemAllowed", ESX.ItemAllowed)
