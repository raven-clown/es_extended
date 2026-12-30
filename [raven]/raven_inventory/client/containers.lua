--@ What other resources show next to the bag: trunks, vaults, stashes. One or two containers, or a list to pick from.
--@ The resource keeps the items and decides about every move, this only shows them and says what the player asked for

--@ boxes[1] and boxes[2] = { id, store, title }
local boxes = {}
local pickerId = nil
local owner = nil
local TARGETS <const> = { "sec", "sec2" }
local KIND_NAMES <const> = { items = "items", accounts = "accounts", weapon = "weapon" }
local MOST_MOVED <const> = 200

local function find(id)
    if Inv.kind ~= "container" or not Inv.open or id == nil then
        return nil
    end
    for slot = 1, 2 do
        if boxes[slot] and boxes[slot].id == id then
            return boxes[slot], slot
        end
    end
end

local function asker()
    return GetInvokingResource and GetInvokingResource() or nil
end

--@ A price is { { kind, name, count, keep }, ... }. The page gets the label and what the player has of it
local function dressPrice(price)
    local out = {}
    for i, entry in ipairs(type(price) == "table" and price or {}) do
        local have, owned = Inv.Find(entry.name, entry.kind)
        if entry.kind == "items" then
            have = Inv.Held(entry.name, "items")
        end
        out[i] = {
            kind = entry.kind,
            name = entry.name,
            label = entry.label or Inv.LabelOf(entry.kind, entry.name),
            count = entry.count,
            keep = entry.keep,
            have = entry.kind == "weapon" and (owned and 1 or 0) or have,
        }
    end
    return out
end

local function copyOf(src)
    local out = {}
    for k, v in pairs(src) do
        out[k] = v
    end
    return out
end

local function dressInfo(info)
    if type(info) ~= "table" then
        return nil
    end
    local out = copyOf(info)
    if type(info.levels) == "table" then
        out.levels = {}
        for i, level in ipairs(info.levels) do
            out.levels[i] = copyOf(level)
            out.levels[i].price = dressPrice(level.price)
        end
    end
    return out
end

local function dressPicker(data)
    local out = copyOf(data)
    out.new = {}
    for i, kind in ipairs(type(data.new) == "table" and data.new or {}) do
        out.new[i] = copyOf(kind)
        out.new[i].price = dressPrice(kind.price)
    end
    return out
end

--@ Puts a container on one side and returns what the page needs of it
local function build(slot, data)
    local box = { id = data.id, title = data.title and string.upper(data.title) or "" }
    box.store = data.store and StoreView.apply(nil, data.store) or nil
    boxes[slot] = box
    return {
        id = data.id,
        items = Inv.FullList(TARGETS[slot], box.store and Inv.StoreList(box.store) or data.items or {}),
        block = data.block or {},
        title = box.title,
        label = data.label or Config.Locale.UI.storage,
        icon = data.icon or "lucide:vault",
        slots = tonumber(data.slots),
        unit = data.unit,
        part = data.part == true,
        all = data.all == true,
        info = dressInfo(data.info),
    }
end

local function mayReplace()
    return Inv.open and Inv.kind == "container" and owner == asker()
end

--@ slot = 1 or 2 puts it into the window this resource has open already
exports("openContainer", function(data)
    if type(data) ~= "table" or data.id == nil then
        return false
    end
    if data.slot and mayReplace() then
        local slot = data.slot == 2 and boxes[1] and 2 or 1
        SendNUIMessage({ action = "box", slot = slot, box = build(slot, data) })
        return true
    end
    if data.slot == 2 or not Inv.CanOpen("container") then
        return false
    end
    boxes, pickerId, owner = {}, nil, asker()
    Inv.Show("container", { action = "secondary", boxes = { build(1, data) } })
    return true
end)

--@ A list to pick a container from, and what the player can get. It asks with raven_inventory:containerPanel
exports("openPicker", function(data)
    if type(data) ~= "table" or data.id == nil then
        return false
    end
    if mayReplace() then
        pickerId = data.id
        SendNUIMessage({ action = "picker", picker = dressPicker(data) })
        return true
    end
    if not Inv.CanOpen("container") then
        return false
    end
    boxes, pickerId, owner = {}, data.id, asker()
    Inv.Show("container", { action = "secondary", boxes = {}, picker = dressPicker(data) })
    return true
end)

--@ Takes one of two containers off the screen, the other one stays
exports("dropContainer", function(id)
    local _, slot = find(id)
    if not slot then
        return false
    end
    if not boxes[2] then
        Inv.Close()
        return true
    end
    table.remove(boxes, slot)
    if slot == 1 then
        Inv.MoveList(TARGETS[2], TARGETS[1])
    end
    SendNUIMessage({ action = "unbox", slot = slot })
    return true
end)

local function setTitle(box, slot, title)
    title = title and string.upper(title)
    if title and title ~= box.title then
        box.title = title
        SendNUIMessage({ action = "title", slot = slot, title = title })
    end
end

exports("refreshContainer", function(id, items, title)
    local box, slot = find(id)
    if box then
        Inv.PatchList(TARGETS[slot], items or {})
        setTitle(box, slot, title)
    end
end)

exports("patchContainer", function(id, payload, title)
    local box, slot = find(id)
    if box and type(payload) == "table" and (box.store or not payload.d) then
        box.store = StoreView.apply(box.store, payload)
        Inv.PatchList(TARGETS[slot], Inv.StoreList(box.store))
        setTitle(box, slot, title)
    end
end)

--@ New name, rights, level or slots of a container: { info, label, slots }
exports("setContainerInfo", function(id, data)
    local _, slot = find(id)
    if slot and type(data) == "table" then
        SendNUIMessage({ action = "info", slot = slot, info = dressInfo(data.info), label = data.label, slots = tonumber(data.slots) or false })
    end
end)

--@ Answers to what a page of a container asked for. page is "people" or "history"
exports("setContainerPage", function(id, page, data)
    local _, slot = find(id)
    if not slot or type(data) ~= "table" then
        return
    end
    if page == "history" then
        data = copyOf(data)
        local rows = {}
        for i, row in ipairs(data.rows or {}) do
            rows[i] = copyOf(row)
            rows[i].label = Inv.LabelOf(row.kind, row.name)
        end
        data.rows = rows
    end
    SendNUIMessage({ action = "page", slot = slot, page = page, data = data })
end)

--@ A move between the bag and a container, or with act "pass" from one container into the other
function Inv.MoveContainer(act, kind, item, amount)
    local from = find(item.box)
    local to = act == "pass" and find(item.to) or nil
    if not from or act == "pass" and (not to or to == from) then
        return
    end
    local base, piece = Inv.ForHooks(kind, item.name)
    if not Inv.Allowed("WillMove", from.id, act, kind, base, amount, piece) then
        return
    end
    Inv.Sound("move")
    if act ~= "put" and kind == "weapon" and tonumber(item.slot) then
        amount = { slot = math.floor(tonumber(item.slot)), ammo = tonumber(item.count) }
    end
    TriggerEvent("raven_inventory:containerAction", from.id, act, kind, item.name, amount, { part = item.part == true, to = to and to.id or nil })
end

--@ Everything the player sees in one place at once
RegisterNUICallback("moveAll", function(data, cb)
    cb({ ok = true })
    local act = data.action
    local from = find(data.box)
    local to = act == "pass" and find(data.to) or nil
    if Inv.blocked or not from or act ~= "put" and act ~= "take" and act ~= "pass" or act == "pass" and (not to or to == from) or type(data.items) ~= "table" then
        return
    end
    local list = {}
    for i = 1, math.min(#data.items, MOST_MOVED) do
        local item = data.items[i]
        local kind = type(item) == "table" and KIND_NAMES[item.type]
        if kind and type(item.name) == "string" then
            local base, piece = Inv.ForHooks(kind, item.name)
            if Inv.Allowed("WillMove", from.id, act, kind, base, tonumber(item.count) or 0, piece) then
                list[#list + 1] = { kind = kind, name = item.name, count = tonumber(item.count) or 0 }
            end
        end
    end
    if #list > 0 then
        Inv.Sound("move")
        TriggerEvent("raven_inventory:containerAll", from.id, act, list, to and to.id or nil)
    end
end)

--@ What the player asked for on a page of a container or in the list
RegisterNUICallback("panel", function(data, cb)
    cb({ ok = true })
    if Inv.blocked or not Inv.open or Inv.kind ~= "container" or type(data.act) ~= "string" then
        return
    end
    local box = find(data.id)
    local id = box and box.id or pickerId ~= nil and data.id == pickerId and pickerId or nil
    if id ~= nil then
        TriggerEvent("raven_inventory:containerPanel", id, data.act, type(data.data) == "table" and data.data or {})
    end
end)

--@ The window closed
function Inv.ContainersClosed()
    local closed, listed = boxes, pickerId
    boxes, pickerId, owner = {}, nil, nil
    for slot = 1, 2 do
        if closed[slot] then
            TriggerEvent("raven_inventory:containerClosed", closed[slot].id)
        end
    end
    if listed ~= nil then
        TriggerEvent("raven_inventory:containerClosed", listed)
    end
end
