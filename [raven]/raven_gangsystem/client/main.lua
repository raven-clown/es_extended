local L = Config.Locale
local notice = RavenNotice.new(L)
local RESOURCE <const> = GetCurrentResourceName()
local ANSWER_MS <const> = 12000
local NEAR_MOST <const> = 24

GangLimits.fix(Config)
local kinds = GangKinds.build(Config)
local on = kinds.features

local PAGES <const> = { board = "board", council = "council", story = "story", rank = "ranking" }

local page, shown, asked = false, false, false
local mine, blocked = {}, {}
--@ Resources that keep the banner of the stories away
local quiet = {}
--@ Requests of the page: { [id] = callback }
local pending, lastId = {}, 0
--@ An invitation that waits for an answer: { till }
local invited = nil

local function send(action, data)
    data = data or {}
    data.action = action
    SendNUIMessage(data)
end

local function reason(why)
    if type(why) == "number" then
        return notice.key(why)
    end
    return why
end

local function say(why, kind)
    local text = type(why) == "string" and type(L[why]) == "string" and L[why] or why
    if type(text) == "string" then
        Config.Hooks.Notify(text, kind, L[why] and why or nil)
    end
end

RegisterNetEvent("raven_gangsystem:notify", function(...)
    Config.Hooks.Notify(notice.read(...))
end)

local function finish(id, value, why)
    local cb = pending[id]
    if cb then
        pending[id] = nil
        cb(value, reason(why))
    end
end

RegisterNetEvent("raven_gangsystem:answer", finish)

---@param event string "look" or "act"
---@param cb fun(value: any, why: string|nil)
local function ask(event, cb, what, ...)
    lastId = lastId + 1
    local id = lastId
    pending[id] = cb
    TriggerServerEvent("raven_gangsystem:" .. event, id, what, ...)
    SetTimeout(ANSWER_MS, function()
        finish(id, false, "no_answer")
    end)
end

--@ The server only knows the model. Its name and kind are in the game
local function dress(list)
    for _, car in ipairs(list) do
        local model = math.tointeger(tonumber(car.model)) or joaat(tostring(car.model))
        local code = GetDisplayNameFromVehicleModel(model)
        local label = GetLabelText(code)
        car.code, car.label = code, label ~= "NULL" and label or code
        car.class = IsModelInCdimage(model) and GetVehicleClassFromName(model) or nil
    end
end

--@ Names for what the server only calls by its kind and name
local function nameThings(list)
    for _, thing in ipairs(list) do
        local label = thing.label
        if thing.kind == GangGoods.VEHICLE then
            thing.model = thing.name
            dress({ thing })
        end
        thing.label = label or thing.label or Config.FrameworkItemLabel(thing.name)
    end
end

--@ Entries of the history with a thing where others have a player
local THINGS <const> = {}
for _, name in ipairs({ "ticket_trade", "bought", "welfare_take", "reward", "reward_take" }) do
    THINGS[GangDeeds.id(name)] = true
end

local function nameDeeds(rows)
    for _, row in ipairs(rows) do
        row.thing = THINGS[row.what] and GangGoods.unpack(row.who) or nil
        if row.thing then
            nameThings({ row.thing })
        end
    end
end

--@ What an answer needs from the game before the page gets it
local FINISH <const> = {
    cars = function(value)
        dress(value.rows)
    end,
    stored = function(value)
        for _, row in ipairs(value.rows) do
            row.label = Config.FrameworkItemLabel(row.item)
        end
    end,
    shop = function(value)
        nameThings(value.rows)
        nameThings(value.trades)
    end,
    welfare = function(value)
        nameThings(value.store)
        for _, level in ipairs(value.levels or {}) do
            nameThings(level.goods)
        end
    end,
    history = function(value)
        nameDeeds(value.rows)
    end,
    prizes = function(value)
        for _, entry in ipairs(value.prizes) do
            nameThings(entry.goods)
        end
    end,
    rewards = function(value)
        for _, row in ipairs(value.rows) do
            nameThings({ row.thing })
        end
    end,
}
FINISH.choices, FINISH.log, FINISH.taken, FINISH.won = FINISH.cars, FINISH.history, FINISH.history, FINISH.rewards

--@ The server knows every item, but which vehicles there are only the game does
local function noSuchCar(goods)
    for _, good in ipairs(type(goods) == "table" and goods or {}) do
        if type(good) == "table" and good.kind == GangGoods.VEHICLE and not IsModelInCdimage(joaat(tostring(good.name))) then
            return true
        end
    end
    return false
end

---@param given any What the council wants to give: a list of prizes, or { goods }
local function wrongCar(what, given)
    if what ~= "o_prizes" and what ~= "o_reward" or type(given) ~= "table" then
        return false
    end
    for _, entry in ipairs(what == "o_reward" and { given } or given) do
        if type(entry) == "table" and noSuchCar(entry.goods) then
            return true
        end
    end
    return false
end

local function close()
    asked = false
    if not shown then
        return
    end
    shown = false
    SetNuiFocus(false, false)
    if Config.Blur then
        TriggerScreenblurFadeOut(150)
    end
    send("close")
    TriggerServerEvent("raven_gangsystem:close")
    RavenHooks.run("Closed")
end

--@ Which resources a right belongs to run now, as one text
local function running()
    local out = {}
    for i = 1, #kinds.rights do
        for _, name in ipairs(kinds.rights[i].resources) do
            out[#out + 1] = GetResourceState(name) == "started" and name or ""
        end
    end
    return table.concat(out, ",")
end

--@ How this player reaches the server, for uploaded logos
local function address()
    return ("http://%s/%s"):format(GetCurrentServerEndpoint() or "127.0.0.1:30120", RESOURCE)
end

local function windowConfig()
    return GangWindow.build(Config, kinds, function(resource)
        return GetResourceState(resource) == "started"
    end, address())
end

local others = nil

--@ The garage or another resource with rights started or stopped after the page was made
local function refresh()
    local now = running()
    if now ~= others then
        others = now
        send("config", { config = windowConfig() })
    end
end

local function show(name, data, viewOnly)
    refresh()
    shown = true
    SetNuiFocus(true, true)
    if Config.Blur then
        TriggerScreenblurFadeIn(250)
    end
    send("open", { page = name, data = data, viewOnly = viewOnly == true })
    RavenHooks.run("Opened")
    CreateThread(function()
        while shown do
            if not Config.WhileDead and IsEntityDead(PlayerPedId()) then
                close()
            end
            Wait(500)
        end
    end)
end

---@param name string|nil "mine", "board", "rank", "story" or "council"
---@param viewOnly boolean|nil Without buttons
---@return boolean asked
local function open(name, viewOnly)
    if not on.window or shown or asked or not page or not Config.FrameworkLoaded() or next(blocked) or IsPauseMenuActive() then
        return false
    end
    if not Config.WhileDead and IsEntityDead(PlayerPedId()) then
        return false
    end
    name = PAGES[name] and name or "mine"
    local allowed, why = RavenHooks.allow("CanOpen", name)
    if not allowed then
        say(why or "cannot", "error")
        return false
    end
    asked = true
    ask("look", function(value, no)
        --@ Closed again, or blocked, while the server answered
        if not asked then
            if value then
                TriggerServerEvent("raven_gangsystem:close")
            end
            return
        end
        asked = false
        if value then
            show(name, value, viewOnly)
        else
            say(no or "failed", "error")
        end
    end, "open", name)
    return true
end

if on.window and Config.Open.command then
    RegisterCommand(Config.Open.command, function()
        if shown then
            close()
        else
            open()
        end
    end, false)
    if Config.Open.key then
        RegisterKeyMapping(Config.Open.command, L.key_open, "keyboard", Config.Open.key)
    end
end

--@ Players near this one, the closest first
local function around()
    local me = PlayerPedId()
    local at, out = GetEntityCoords(me), {}
    local far = math.max(tonumber(Config.Invite.distance) or 0, 1.0)
    for _, player in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(player)
        if ped ~= me and ped ~= 0 then
            local distance = #(at - GetEntityCoords(ped))
            if distance <= far then
                out[#out + 1] = { GetPlayerServerId(player), distance }
            end
        end
    end
    table.sort(out, function(a, b)
        return a[2] < b[2]
    end)
    local ids = {}
    for i = 1, math.min(NEAR_MOST, #out) do
        ids[i] = out[i][1]
    end
    return ids
end

--@ { event, what, args, count }. Empty places in args are false, a list with holes does not survive the way
RegisterNUICallback("ask", function(data, cb)
    if data.event ~= "look" and data.event ~= "act" or type(data.what) ~= "string" or type(data.args) ~= "table" then
        return cb({ why = "failed" })
    end
    local args, count = data.args, math.min(5, math.tointeger(data.count) or 0)
    if data.what == "near" then
        args, count = { around() }, 1
    end
    for i = 1, count do
        if type(args[i]) == "number" then
            args[i] = math.tointeger(args[i]) or args[i]
        end
    end
    if wrongCar(data.what, args[2]) then
        return cb({ why = "unknown_thing" })
    end
    --@ The inventory takes the mouse, so this window has to be shut before the vault opens
    if data.what == "vault_open" then
        cb({ value = true })
        close()
        return ask("act", function(value, why)
            if not value then
                say(why or "failed", "error")
            end
        end, "vault_open", table.unpack(args, 1, count))
    end
    ask(data.event, function(value, why)
        if value and data.event == "look" and FINISH[data.what] then
            FINISH[data.what](value)
        end
        cb({ value = value, why = why })
    end, data.what, table.unpack(args, 1, count))
end)

--@ Everything that can be a prize, with the names players read. The server looks at what was picked again
RegisterNUICallback("goods", function(_, cb)
    if not on.prizes then
        return cb({})
    end
    local out, vehicles = Config.FrameworkGoods(), {}
    for i, name in ipairs(GetAllVehicleModels()) do
        local kind = GangGoods.typeOf(GetVehicleClassFromName(joaat(name)))
        if kind and GangGoods.garageFor(Config.Prizes.garage, kind) then
            vehicles[#vehicles + 1] = { kind = GangGoods.VEHICLE, name = name:lower(), model = name, type = kind }
        end
        if i % 200 == 0 then
            Wait(0)
        end
    end
    dress(vehicles)
    cb({ list = table.move(vehicles, 1, #vehicles, #out + 1, out) })
end)

RegisterNUICallback("close", function(_, cb)
    cb({})
    close()
end)

local SOUNDS <const> = { click = "SELECT", back = "BACK", error = "ERROR" }

RegisterNUICallback("sound", function(data, cb)
    cb({})
    if Config.Sounds and SOUNDS[data.name] then
        PlaySoundFrontend(-1, SOUNDS[data.name], "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
    end
end)

--@ The key the player has for a command now. The one of the config is only the first one
local function keyOf(command, fallback)
    local name = GetControlInstructionalButton(0, joaat(command) | 0x80000000, true)
    return type(name) == "string" and name:match("^t_(.+)$") or fallback
end

RegisterNUICallback("ready", function(_, cb)
    page = true
    others = running()
    cb({ locale = L, config = windowConfig() })
end)

if on.window and on.invite then
    local function answer(yes)
        if not invited or invited < GetGameTimer() then
            invited = nil
            return
        end
        invited = nil
        send("invite", {})
        ask("act", function(value, why)
            if not value then
                say(why or "failed", "error")
            end
        end, "answer", yes)
    end

    RegisterNetEvent("raven_gangsystem:invited", function(gang, by, seconds)
        invited = GetGameTimer() + seconds * 1000
        send("invite", { gang = gang, by = by, seconds = seconds, yes = keyOf("gang_yes", Config.Invite.yes), no = keyOf("gang_no", Config.Invite.no) })
        if Config.Sounds then
            PlaySoundFrontend(-1, "Event_Start_Text", "GTAO_FM_Events_Soundset", true)
        end
    end)

    RegisterCommand("gang_yes", function()
        answer(true)
    end, false)
    RegisterCommand("gang_no", function()
        answer(false)
    end, false)
    RegisterKeyMapping("gang_yes", L.key_yes, "keyboard", Config.Invite.yes)
    RegisterKeyMapping("gang_no", L.key_no, "keyboard", Config.Invite.no)

    RegisterNUICallback("answer", function(data, cb)
        cb({})
        answer(data.yes == true)
    end)
end

RegisterNetEvent("raven_gangsystem:mine", function(list)
    mine = list or {}
    for _, gang in ipairs(mine) do
        gang.logo = GangLogo.address(gang.logo, RESOURCE, (GangLogo.base(Config.Logo, address())))
    end
    TriggerEvent("raven_gangsystem:gang", mine[1])
    if shown then
        local ids = {}
        for i, gang in ipairs(mine) do
            ids[i] = gang.id
        end
        send("mine", { ids = ids })
    end
end)

RegisterNetEvent("raven_gangsystem:changed", function(change, me)
    if shown then
        send("changed", { change = change, me = me })
    end
end)

RegisterNetEvent("raven_gangsystem:office", function(change)
    if shown then
        send("office", { change = change })
    end
end)

RegisterNetEvent("raven_gangsystem:board", function(id, gang, rev)
    if shown then
        send("board", { id = id, gang = gang, rev = rev })
    end
end)

RegisterNetEvent("raven_gangsystem:cars", function(gangId)
    if shown then
        send("cars", { id = gangId })
    end
end)

RegisterNetEvent("raven_gangsystem:vault", function(gangId)
    if shown then
        send("vault", { id = gangId })
    end
end)

RegisterNetEvent("raven_gangsystem:welfare", function(gangId)
    if shown then
        send("welfare", { id = gangId })
    end
end)

RegisterNetEvent("raven_gangsystem:rank", function(board)
    if shown then
        send("rank", { board = board })
    end
end)

RegisterNetEvent("raven_gangsystem:away", function(parts)
    if shown then
        send("away", { parts = parts or {} })
    end
end)

RegisterNetEvent("raven_gangsystem:story", function(story)
    if shown then
        send("story", { story = story })
    end
end)

if on.banner then
    RegisterNetEvent("raven_gangsystem:banner", function(story, what)
        if page and Config.FrameworkLoaded() and not next(quiet) then
            send("banner", { story = story, what = what })
        end
    end)
end

RegisterNetEvent(Config.EventRoute.playerLogout, function()
    close()
    mine, invited = {}, nil
    TriggerEvent("raven_gangsystem:gang", nil)
    send("logout")
end)

if on.window and #Config.Places > 0 then
    RavenPoints.showText = Config.Hooks.ShowText or RavenPoints.showText
    RavenPoints.hideText = Config.Hooks.HideText or RavenPoints.hideText
    RavenPoints.whileDead = Config.WhileDead == true
    RavenPoints.input(Config.Interact.command, L.key_use, Config.Interact.key, function(p)
        open(p.page)
    end)
    for _, place in ipairs(Config.Places) do
        if not PAGES[place.page] or on[PAGES[place.page]] then
            RavenPoints.add({
                kind = "gang", page = place.page, coords = place.coords, radius = place.radius or 2.0, marker = place.marker, blip = place.blip,
                object = place.object, ped = place.ped, title = place.title, vehicle = false, text = place.text or L.place,
            })
        end
    end
    RavenPoints.refreshBlips()
end

--@ { id, type, name, tag, color, shape, logo, tier, rank, rankName, reserve } or nil. logo is an address for an <img>, or nil. kind picks one with Config.OnePerType
exports("getGang", function(kind)
    for _, gang in ipairs(mine) do
        if not kind or gang.type == kind then
            return gang
        end
    end
end)

--@ All of them, for somebody in one of each type
exports("getGangs", function()
    return mine
end)

exports("open", open)

exports("close", function()
    local was = shown
    close()
    return was
end)

exports("isOpen", function()
    return shown
end)

--@ Keeps the window shut, for a cutscene or a minigame. Every resource lifts only its own
exports("block", function(state)
    local by = GetInvokingResource() or RESOURCE
    blocked[by] = state ~= false or nil
    if blocked[by] then
        close()
    end
end)

--@ Keeps the banner with the points of a story off this screen. Every resource lifts only its own, and one that stops lifts it too.
--@ A banner that was missed does not come later
exports("hideBanner", function(state)
    local by = GetInvokingResource() or RESOURCE
    quiet[by] = state ~= false or nil
    if quiet[by] and page and on.banner then
        send("banner", {})
    end
end)

AddEventHandler("onClientResourceStart", function()
    if shown then
        refresh()
    end
end)

AddEventHandler("onClientResourceStop", function(name)
    blocked[name], quiet[name] = nil, nil
    if name == RESOURCE and shown then
        shown = false
        SetNuiFocus(false, false)
        if Config.Blur then
            TriggerScreenblurFadeOut(0)
        end
    elseif shown then
        --@ It still counts as started while this event runs
        SetTimeout(500, refresh)
    end
end)
