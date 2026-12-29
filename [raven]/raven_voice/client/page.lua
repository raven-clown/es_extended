VoicePage = {}

local KVP_CLICKS <const> = "raven_voice_clicks"
local look <const> = Config.Plate

--@ The ranges of the config in their order, before a script adds one or takes one away. range_1 of the texts is the first
local names = {}
for i = 1, #Voice.ranges do
    names[i] = Voice.ranges[i][2]
end

local loaded = false
--@ What the page knows, so only a change goes to it
local shown = {}
local covered = false

local function set(changes)
    local send = nil
    for key, value in pairs(changes) do
        if shown[key] ~= value then
            shown[key] = value
            send = send or { action = "set" }
            send[key] = value
        end
    end
    if send and loaded then
        SendNUIMessage(send)
    end
end

local function hudRuns()
    return look.hud and GetResourceState(look.hud) == "started" or false
end

local function shape()
    local wanted = Voice.settings.features.plate
    set({ shown = wanted and not covered, hud = hudRuns() })
end

--@ Only what the plate shows. range = { index, name } goes as two values
---@param changes table
function VoicePage.set(changes)
    set(changes)
end

---@param on boolean
function VoicePage.click(on)
    if not loaded or not Voice.settings.features.clicks or GetResourceKvpInt(KVP_CLICKS) == 2 then
        return
    end
    local volume = Voice.volume(on and "click_on" or "click_off")
    if volume > 0 then
        SendNUIMessage({ action = "click", on = on, volume = volume / 100 })
    end
end

function VoicePage.setClicks(on)
    SetResourceKvpInt(KVP_CLICKS, on and 1 or 2)
end

RegisterNUICallback("ready", function(_, cb)
    loaded = true
    shape()
    local all = {}
    for key, value in pairs(shown) do
        all[key] = value
    end
    cb({
        plate = {
            side = look.side, edge = look.edge, x = look.x, y = look.y, scale = look.scale,
            range = look.range, radio = look.radio, call = look.call, withHud = look.withHud, names = names,
        },
        clicks = Config.Clicks,
        texts = Config.Locale,
        now = all,
    })
end)

for _, event in ipairs({ "onClientResourceStart", "onClientResourceStop" }) do
    AddEventHandler(event, function(resource)
        if resource == look.hud then
            --@ While it stops it still counts as started
            SetTimeout(200, shape)
        end
    end)
end

Voice.onSettings(shape)

CreateThread(function()
    while true do
        Wait(500)
        if Voice.settings.features.plate then
            local now = RavenHooks.ask("Covered", false)
            now = now and now ~= 0 or false
            if now ~= covered then
                covered = now
                shape()
            end
        end
    end
end)
