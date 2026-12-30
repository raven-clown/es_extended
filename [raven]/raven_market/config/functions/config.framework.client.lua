--@ What the client reads from the framework and from the gangs. All of it is only for showing, the server decides on its own
local ESX = exports.raven_core:getSharedObject()

---@return boolean true once the player has a character
function Config.FrameworkLoaded()
    return ESX.IsPlayerLoaded()
end

--@ { name, grade, onDuty } of the character. job is what a job event sent, when there is one
---@param job table|nil the job an event sent, nil to ask for it
---@return table|nil { name, grade }
function Config.FrameworkJob(job)
    return job or ESX.GetPlayerData().job
end

--@ What a player reads for an item, a weapon or an account. The name when there is no label
---@param name string the name of the item
---@return string the label, or the name when there is no such item
function Config.FrameworkItemLabel(name)
    if type(name) ~= "string" then
        return tostring(name)
    end
    if name:sub(1, 7) == "WEAPON_" then
        local known, weapon = pcall(ESX.GetWeaponLabel, name)
        return known and weapon and weapon ~= "" and weapon or name
    end
    local ok, label = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    if ok and label then
        return label
    end
    for _, account in ipairs(ESX.GetPlayerData().accounts or {}) do
        if account.name == name then
            return account.label or name
        end
    end
    return name
end

---@param name string An item
---@return number weight, integer|nil limit nil without a limit
function Config.FrameworkItemWeight(name)
    local ok, _, weight, limit = pcall(exports.raven_core.GetItemInfo, exports.raven_core, name)
    limit = ok and math.tointeger(tonumber(limit)) or -1
    return ok and tonumber(weight) or 0, limit >= 0 and limit or nil
end

--@ A bag without a limit counts to the end of the numbers
local BIG_WEIGHT <const> = 2 ^ 31

--@ What the player carries, so the popup can show what still fits
---@return table bag { weight, max = nil without a limit, have = { [name of an item or a weapon] = count } }
function Config.FrameworkBag()
    local data = ESX.GetPlayerData()
    local max = tonumber(data.maxWeight)
    local out = { weight = 0, max = max and max < BIG_WEIGHT and max or nil, have = {} }
    for _, item in pairs(data.inventory or {}) do
        local count = tonumber(item.count) or 0
        out.weight = out.weight + count * (tonumber(item.weight) or 0)
        --@ Every piece of an item with uses counts for its main name too
        for name in pairs({ [item.name] = true, [item.base or item.name] = true }) do
            out.have[name] = (out.have[name] or 0) + count
        end
    end
    for _, weapon in pairs(data.loadout or {}) do
        out.have[weapon.name] = 1
    end
    return out
end

--@ The gangs of the player, so a place of a gang is only on their map: { { id, type, tag }, ... }
---@param types string[] The types the places ask for
---@return table[]|nil gangs nil when raven_gangsystem is not there, then these places are hidden
function Config.GangsHere(types)
    if GetResourceState("raven_gangsystem") ~= "started" then
        return nil
    end
    local ok, list = pcall(function()
        return exports.raven_gangsystem:getGangs()
    end)
    if ok and type(list) == "table" then
        return list
    end
    local out, seen = {}, {}
    local function add(...)
        local args = table.pack(...)
        local found, gang = pcall(function()
            return exports.raven_gangsystem:getGang(table.unpack(args, 1, args.n))
        end)
        if found and type(gang) == "table" and gang.id and not seen[gang.id] then
            seen[gang.id] = true
            out[#out + 1] = gang
        end
    end
    add()
    for _, kind in ipairs(types) do
        add(kind)
    end
    return out
end
