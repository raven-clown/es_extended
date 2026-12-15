StoreView = {}

local function copy(src)
    local out = {}
    for k, v in pairs(src or {}) do
        out[k] = v
    end
    return out
end

local function merge(into, changes)
    for name, value in pairs(changes or {}) do
        if type(value) == "table" then
            into[name] = #value > 0 and copy(value) or nil
        else
            into[name] = value > 0 and value or nil
        end
    end
end

local function copyWeapons(src)
    local out = {}
    for name, list in pairs(src or {}) do
        if type(list) == "table" and #list > 0 then
            out[name] = copy(list)
        end
    end
    return out
end

---@param state table? the store as the client last saw it
---@param payload table full store { i, a, w } or a change { d = true, i?, a?, w? }
---@return table state
function StoreView.apply(state, payload)
    if type(payload) ~= "table" then
        return state or { i = {}, a = {}, w = {} }
    end
    if not payload.d or not state then
        return { i = copy(payload.i), a = copy(payload.a), w = copyWeapons(payload.w) }
    end
    merge(state.i, payload.i)
    merge(state.a, payload.a)
    merge(state.w, payload.w)
    return state
end

---@param state table
---@param itemLabel fun(name: string): string?
---@param accountLabel fun(name: string): string?
---@return table source { accounts, inventory, loadout } as Inv.BuildList reads it
function StoreView.source(state, itemLabel, accountLabel)
    local accounts, inventory, loadout = {}, {}, {}
    for name, money in pairs(state.a) do
        accounts[#accounts + 1] = { name = name, label = accountLabel(name) or name, money = money }
    end
    for name, count in pairs(state.i) do
        inventory[#inventory + 1] = { name = name, label = itemLabel(name) or name, count = count }
    end
    for name, list in pairs(state.w) do
        for slot = 1, #list do
            loadout[#loadout + 1] = { name = name, ammo = list[slot], slot = slot }
        end
    end
    return { accounts = accounts, inventory = inventory, loadout = loadout }
end

local function keyOf(entry)
    local key = string.lower(entry.type or "items") .. "::" .. string.lower(entry.name)
    return entry.slot and (key .. "#" .. entry.slot) or key
end

StoreView.keyOf = keyOf

---@param sent table<string, table> key -> entry the UI already has
---@param list table[] the full list the UI should show
---@return table<string, table> now, table[] set, string[] del
function StoreView.diff(sent, list)
    local now, set, del = {}, {}, {}
    for i = 1, #list do
        local e = list[i]
        local k = keyOf(e)
        now[k] = e
        local p = sent[k]
        if not p or p.count ~= e.count or p.label ~= e.label or p.category ~= e.category then
            set[#set + 1] = e
        end
    end
    for k in pairs(sent) do
        if not now[k] then
            del[#del + 1] = k
        end
    end
    return now, set, del
end

---@param list table[]
---@return table<string, table>
function StoreView.index(list)
    local out = {}
    for i = 1, #list do
        out[keyOf(list[i])] = list[i]
    end
    return out
end
