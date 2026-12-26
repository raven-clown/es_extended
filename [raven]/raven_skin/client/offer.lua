SkinOffer = {}

--@ The question whether the player wants an outfit somebody sends them, and its two keys. No mouse, so they can go on with what they do

local Offer, Window = SkinOffer, SkinWindow
local L <const> = Config.Locale

local rules <const> = type(Config.Wardrobe) == "table" and Config.Wardrobe or {}
local keys <const> = type(rules.keys) == "table" and rules.keys or {}
--@ ms before the keys count, somebody may be pressing them for something else when the question comes up. And ms after the answer in which
--@ the same press does nothing else
local READ <const>, AFTER <const> = 1000, 500

--@ { id, since }
local open, answered = nil, nil

---@return boolean also right after an answer
function Offer.open()
    return open ~= nil or answered ~= nil and GetGameTimer() - answered < AFTER
end

local function hide()
    open = nil
    Window.send("offer")
end

local function answer(yes)
    if open and GetGameTimer() - open.since >= READ then
        local id = open.id
        answered = GetGameTimer()
        hide()
        TriggerServerEvent("raven_skin:offer", id, yes)
    end
end

--@ The keys are commands, so every player can put them on other keys in the settings of the game
local function key(name, text, usual, yes)
    local command = "raven_skin_" .. name
    RegisterCommand("+" .. command, function()
        if not IsPauseMenuActive() then
            answer(yes)
        end
    end, false)
    RegisterCommand("-" .. command, function()
    end, false)
    RegisterKeyMapping("+" .. command, text, "keyboard", usual)
    --@ What is written on the key the player really uses
    return function()
        local shown = GetControlInstructionalButton(0, joaat("+" .. command) | 0x80000000, true)
        return type(shown) == "string" and shown:match("^t_(.+)$") or usual
    end
end

---@param book table
function Offer.start(book)
    if not book.features.wardrobe or not book.features.wardrobe.send then
        return
    end
    local yes, no = key("yes", L.key_yes, tostring(keys.yes or "E"), true), key("no", L.key_no, tostring(keys.no or "Q"), false)

    ---@param name string|false false when names are turned off
    RegisterNetEvent("raven_skin:offer", function(id, from, name, outfit)
        open = { id = id, since = GetGameTimer() }
        Window.send("offer", { offer = { name = name or L.ui.player:format(from), outfit = outfit, seconds = book.wardrobe.seconds, yes = yes(), no = no() }, locale = L.ui, side = (Config.Look or {}).side })
    end)

    RegisterNetEvent("raven_skin:offerGone", function(id)
        if open and open.id == id then
            hide()
        end
    end)

    --@ With a panel open the keys do not reach the game, then the buttons of the question can be clicked
    RegisterNUICallback("answer", function(data, cb)
        cb({ ok = true })
        if type(data) == "table" then
            answer(data.yes == true)
        end
    end)
end

--@ The player is on the way out of this character
function Offer.gone()
    if open then
        hide()
    end
end

return Offer
