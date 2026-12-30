local panels = RavenPanels.new(Config, RavenNote.new(Config))
local page = NotifyPage
local OWN <const> = GetCurrentResourceName()
--@ How much smaller a prompt in the world gets until it is too far away to be seen
local SHRINK <const> = 0.3

local prompts, order = {}, {}
local onPage = nil
local following = false
local sentX, sentY, sentS = nil, nil, nil

local function truthy(value)
    return value and value ~= 0
end

local function round(value)
    return math.floor(value * 10000 + 0.5) / 10000
end

--@ Where a prompt in the world is on the screen, 0 to 1 from the left and the top, and how large. nil while it can not be seen
local function onScreen(note)
    local at = note.at
    if note.entity then
        if not truthy(DoesEntityExist(note.entity)) then
            return nil
        end
        at = GetEntityCoords(note.entity)
    end
    local x, y, z = at.x + 0.0, at.y + 0.0, at.z + note.offset
    local gap = #(GetEntityCoords(PlayerPedId()) - vector3(x, y, z))
    if gap > note.distance then
        return nil
    end
    local seen, left, top = GetScreenCoordFromWorldCoord(x, y, z)
    if not truthy(seen) then
        return nil
    end
    return round(left), round(top), round(1 - SHRINK * gap / note.distance)
end

--@ Says it only when something moved. The page takes it without waiting for anything else
local function place(note)
    local x, y, s = onScreen(note)
    if page.ready() and (x ~= sentX or y ~= sentY or s ~= sentS) then
        sentX, sentY, sentS = x, y, s
        page.send({ action = "promptAt", x = x or -1, y = y or -1, s = s or 1 })
    end
    return x ~= nil
end

local function follow()
    if following then
        return
    end
    following = true
    CreateThread(function()
        while onPage and onPage.note.world do
            Wait(place(onPage.note) and 0 or 100)
        end
        following = false
    end)
end

--@ The page has room for one prompt, the one that was shown last. quiet leaves out its sound
local function refresh(quiet)
    local top = prompts[order[#order]]
    if top == onPage then
        return
    end
    onPage = top
    if top and top.note.world then
        --@ First where, then what, so it never shows up somewhere else for a moment
        sentX = nil
        place(top.note)
        follow()
    end
    page.send({ action = "prompt", note = top and top.note or nil })
    page.hold("prompt", top ~= nil)
    if top and not quiet then
        page.play(top.note.sound, top.note)
    end
end

local function forgetPrompt(key)
    if not prompts[key] then
        return false
    end
    prompts[key] = nil
    for i = #order, 1, -1 do
        if order[i] == key then
            table.remove(order, i)
        end
    end
    return true
end

local function same(a, b)
    if type(a) ~= "table" or type(b) ~= "table" then
        return a == b
    end
    for key, value in pairs(a) do
        if not same(value, b[key]) then
            return false
        end
    end
    for key in pairs(b) do
        if a[key] == nil then
            return false
        end
    end
    return true
end

local function showPrompt(options, owner)
    local id = type(options) == "table" and options.id
    local key = id and tostring(id) or owner or OWN
    local text, kind = options, nil
    if type(options) == "table" then
        text, kind = options.text, options.kind
    end
    --@ Many scripts call this every frame. One that did not change keeps its place, or two of them would take turns
    local before = prompts[key]
    local plain = type(options) ~= "table" or not panels.dressed(options)
    if before and plain and before.plain and before.text == text and before.kind == kind then
        return true
    end
    local note = panels.prompt(options)
    if not note then
        return false
    end
    if before and same(before.note, note) then
        return true
    end
    local entry = { note = note, owner = owner, text = text, kind = kind, plain = plain }
    if before and (id or note.at or note.entity) and before.note.entity == note.entity and same(before.note.at, note.at) then
        --@ The same prompt at the same place with another text, a countdown for example. It neither comes to the front nor sounds again
        prompts[key] = entry
        refresh(true)
        return true
    end
    forgetPrompt(key)
    prompts[key] = entry
    order[#order + 1] = key
    refresh()
    return true
end

local function hidePrompt(id, owner)
    local done = forgetPrompt(id and tostring(id) or owner or OWN)
    refresh()
    return done
end

exports("prompt", function(options)
    return showPrompt(options, GetInvokingResource())
end)
exports("hidePrompt", function(id)
    return hidePrompt(id, GetInvokingResource())
end)

--@ The key of a prompt with hold went down (true) or came up. The script that shows it decides what happens, this only fills the key
---@return boolean shown
local function holdPrompt(on, id, owner)
    local entry = prompts[id and tostring(id) or owner or OWN]
    if not entry or entry ~= onPage or not entry.note.hold then
        return false
    end
    return page.send({ action = "promptHold", on = on == true })
end

exports("holdPrompt", function(on, id)
    return holdPrompt(on, id, GetInvokingResource())
end)

page.calls.prompt = function(owner, options)
    showPrompt(options, owner)
end
page.calls.hidePrompt = function(owner, id)
    hidePrompt(id, owner)
end

--@ The arguments esx_textui uses. owner comes from raven_core, for the script that called ESX.TextUI
exports("TextUI", function(message, kind, owner)
    return showPrompt({ text = message, kind = kind }, page.caller(owner))
end)
exports("HideUI", function(owner)
    return hidePrompt(nil, page.caller(owner))
end)

--@ The one who waits for the export hold: { key, note, owner, range, result, down }
local waiting = nil
local KEY <const> = "raven_notify:hold"

local function endWait(mine, done)
    if waiting ~= mine then
        return
    end
    waiting = nil
    hidePrompt(KEY)
    mine.result:resolve(done)
end

--@ The time runs while the key is down and starts over when it comes up. Away from the place, or dead, it is over
local function watch(mine)
    CreateThread(function()
        while waiting == mine do
            local ped = PlayerPedId()
            local at = mine.note.at
            if truthy(IsEntityDead(ped)) or mine.range and at and #(GetEntityCoords(ped) - vector3(at.x, at.y, at.z)) > mine.range then
                endWait(mine, false)
            elseif mine.down and GetGameTimer() - mine.down >= mine.note.hold then
                endWait(mine, true)
            end
            Wait(mine.down and 0 or 100)
        end
    end)
end

--@ Shows a prompt and waits until the player held the key for hold ms. range is how far they may go from coords.
--@ true when they did, false when they left, died, or something else took its place, nil when it could not start
exports("hold", function(options)
    local owner = GetInvokingResource()
    if type(options) ~= "table" or not Config.Prompt.holdKey then
        return nil
    end
    local own = {}
    for key, value in pairs(options) do
        own[key] = value
    end
    own.id = KEY
    own.hold = options.hold or options.duration or Config.Prompt.hold
    local note = panels.prompt(own)
    if not note or not note.hold then
        return nil
    end
    if waiting then
        endWait(waiting, false)
    end
    local mine = { note = note, owner = owner, range = RavenNote.number(options.range), result = promise.new() }
    waiting = mine
    showPrompt(own, owner)
    watch(mine)
    return Citizen.Await(mine.result)
end)

---@return boolean stopped false when nobody waits
exports("cancelHold", function()
    local mine = waiting
    if mine then
        endWait(mine, false)
    end
    return mine ~= nil
end)

if Config.Prompt.holdKey then
    RegisterCommand("+raven_notify_hold", function()
        --@ Under another prompt nobody sees what the key would do
        if waiting and not waiting.down and onPage == prompts[KEY] and not truthy(IsPauseMenuActive()) then
            waiting.down = GetGameTimer()
            holdPrompt(true, KEY)
        end
    end, false)
    RegisterCommand("-raven_notify_hold", function()
        if waiting and waiting.down then
            waiting.down = nil
            holdPrompt(false, KEY)
        end
    end, false)
    RegisterKeyMapping("+raven_notify_hold", Config.Texts.holdKey or "Hold", "keyboard", Config.Prompt.holdKey)
end

page.cleaners[#page.cleaners + 1] = function(resource)
    if waiting and waiting.owner == resource then
        endWait(waiting, false)
    end
    local gone = {}
    for key, entry in pairs(prompts) do
        if entry.owner == resource then
            gone[#gone + 1] = key
        end
    end
    for i = 1, #gone do
        forgetPrompt(gone[i])
    end
    refresh()
end

RegisterNetEvent(Config.EventRoute and Config.EventRoute.playerLogout or "esx:onPlayerLogout", function()
    if waiting then
        endWait(waiting, false)
    end
end)

--@ The one who waits belongs to another script, which goes on without this one
AddEventHandler("onResourceStop", function(resource)
    if resource == OWN and waiting then
        endWait(waiting, false)
    end
end)
