local SLOTS <const> = math.min(math.max(Config.Shortcuts.slots or 7, 1), 7)
local KEY <const> = "raven_inventory:shortcut:%d:%d"

local tabs = { {}, {} }
local current = 1
local nextUse = 0
local tap = { last = 0, count = 0 }

local function tabIndex(v)
    return (v == "two" or v == 2) and 2 or 1
end

local function slotIndex(v)
    v = math.floor(tonumber(v) or 1)
    return math.min(math.max(v, 1), SLOTS)
end

local function pack(it)
    if type(it) ~= "table" or type(it.name) ~= "string" or it.name == "" then
        return nil
    end

    local kind, name = tostring(it.type or "items"), it.name:sub(1, 64)

    return {
        --@ A place holds the item and not one piece of it, the number left changes with every use
        name = Inv.ForHooks(kind, name),
        type = kind,
        label = tostring(it.label or it.name):sub(1, 64),
        category = tostring(it.category or "items"),
    }
end

local function withCount(it, data)
    if it.type == "items" then
        it.count = Inv.Held(it.name, "items")
    else
        it.count = Inv.Find(it.name, it.type, data)
    end
    return it
end

function Inv.LoadShortcuts()
    if not Config.Shortcuts.enabled then
        return
    end

    tabs = { {}, {} }
    local out = {}
    local data = Config.FrameworkData()

    for tab = 1, 2 do
        for slot = 1, SLOTS do
            local raw = GetResourceKvpString(KEY:format(tab, slot))
            if raw then
                local ok, it = pcall(json.decode, raw)
                it = ok and pack(it)
                if it then
                    tabs[tab][slot] = it
                    out[#out + 1] = { row = tab, slot = slot, item = withCount(it, data) }
                end
            end
        end
    end

    SendNUIMessage({ action = "shortcuts", data = out })
end

function Inv.ShortcutAction(action, payload)
    if not Config.Shortcuts.enabled then
        return
    end

    if action == "shortcut" then
        local tab, slot, it = tabIndex(payload.row), slotIndex(payload.slot), pack(payload.item)
        if not it then
            return
        end
        tabs[tab][slot] = it
        SetResourceKvp(KEY:format(tab, slot), json.encode(it))
    elseif action == "shortcut_move" then
        local from, to = payload.from or {}, payload.to or {}
        local ft, fs = tabIndex(from.row), slotIndex(from.slot)
        local tt, ts = tabIndex(to.row), slotIndex(to.slot)
        local moving = tabs[ft][fs] or pack(payload.item)

        tabs[ft][fs] = nil
        DeleteResourceKvp(KEY:format(ft, fs))

        if moving then
            tabs[tt][ts] = moving
            SetResourceKvp(KEY:format(tt, ts), json.encode(moving))
        end
    elseif action == "shortcut_remove" then
        local tab, slot = tabIndex(payload.row), slotIndex(payload.slot)
        tabs[tab][slot] = nil
        DeleteResourceKvp(KEY:format(tab, slot))
    end
end

RegisterNUICallback("shortcutRow", function(data, cb)
    current = tabIndex(data and data.row)
    cb({ ok = true })
end)

local function flash()
    Inv.HotbarShown(1500)
    SendNUIMessage({ action = "hotbar", mode = "show", row = current })
end

local function useSlot(slot)
    local now = GetGameTimer()
    if now < nextUse or Inv.open or Inv.blocked or Inv.handsUp or not Config.FrameworkLoaded() or (Inv.IsDead() and not Config.UseWhileDead) then
        return
    end
    nextUse = now + (Config.Shortcuts.delay or 500)

    local it = tabs[current][slot]
    if not it then
        return
    end

    CreateThread(function()
        Inv.UseEntry(it)
    end)
    flash()
end

--@ Resources that need the key of the row for themselves right now
local rowOff = {}

exports("rowKey", function(state)
    rowOff[GetInvokingResource() or GetCurrentResourceName()] = state == false or nil
end)

AddEventHandler("onClientResourceStop", function(name)
    rowOff[name] = nil
end)

if not Config.Shortcuts.enabled then
    return
end

for i = 1, SLOTS do
    Config.FrameworkKey(("raven_shortcut_%d"):format(i), Config.Locale.GAME.hotbar_slot:format(i), tostring(i), function()
        useSlot(i)
    end)
end

Config.FrameworkKey("raven_shortcut_toggle", Config.Locale.GAME.hotbar_row, Config.Shortcuts.toggleKey or "TAB", function()
    if next(rowOff) or not Config.FrameworkLoaded() then
        return
    end

    local now = GetGameTimer()

    if now - tap.last <= 500 then
        tap.count = tap.count + 1
    else
        tap.count = 1
        local stamp = now
        SetTimeout(500, function()
            if tap.count == 1 and tap.last == stamp then
                tap.count = 0
                flash()
            end
        end)
    end
    tap.last = now

    if tap.count >= 2 then
        tap.count = 0
        current = current == 1 and 2 or 1
        Inv.HotbarShown(1000)
        SendNUIMessage({ action = "hotbar", mode = "switch", row = current })
    end
end)

if Config.Shortcuts.blockWeaponWheel then
    CreateThread(function()
        while true do
            DisableControlAction(0, 37, true)
            Wait(0)
        end
    end)
end
