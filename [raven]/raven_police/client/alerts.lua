PoliceAlerts = {}

--@ The cases an officer hears of: the cards at the edge of the screen, the key that takes one, and the way there

local Alerts, Me, Keys, People, Wire = PoliceAlerts, PoliceMe, PoliceKeys, PolicePeopleClient, PoliceWire

local features <const>, settings <const> = Me.book.features, Me.book.settings
local rule <const> = settings.alerts
local cards <const> = features.board and features.board.cards or false
local STORE <const> = "raven_police_muted"
local LOOK_MS <const> = 1000
--@ The keys 1 to 9 of the game
local NUMBERS <const> = { 157, 158, 160, 164, 165, 159, 161, 162, 163 }

--@ { [id] = entry } every open case, and { [id] = GetGameTimer } until when its card stays
local cases, shown = {}, {}
local mine = nil
local holding, looking = false, false
--@ { [id of the kind] = true } on this computer, for as long as no phone keeps it
local quiet = {}
local Phone <const> = Config.WorkNotices
local OFF <const>, SILENT <const>, HIDDEN <const> = 1, 2, 8

for name in (GetResourceKvpString(STORE) or ""):gmatch("[^\n]+") do
    quiet[name] = true
end

--@ The places in Config.Kinds this player does not want to see
---@return integer[]
function Alerts.muted()
    local out = {}
    for i, kind in ipairs(settings.kinds) do
        local kept = Phone.read(kind.id)
        if kept and kept.chosen & OFF ~= 0 or not kept and quiet[kind.id] then
            out[#out + 1] = i
        end
    end
    return out
end

local function store()
    local list = {}
    for id in pairs(quiet) do
        list[#list + 1] = id
    end
    SetResourceKvp(STORE, table.concat(list, "\n"))
end

---@return boolean kept false when the server keeps this kind on
function Alerts.mute(index, on)
    local kind = settings.kinds[math.tointeger(index) or 0]
    if not kind then
        return false
    end
    local kept = Phone.read(kind.id)
    if kept and not Phone.write({ kind.id }, on == true and kept.chosen | OFF or kept.chosen & ~OFF) then
        return false
    end
    quiet[kind.id] = on == true or nil
    store()
    return true
end

--@ The choice from before the phone kept it, once for each character
local function hand()
    local first = settings.kinds[1]
    if not next(quiet) or not Me.may("take") or not first or not Phone.read(first.id) or Phone.chose() then
        return
    end
    local list = {}
    for _, kind in ipairs(settings.kinds) do
        if quiet[kind.id] then
            list[#list + 1] = kind.id
        end
    end
    if #list > 0 then
        Phone.write(list, OFF)
    end
end

--@ How many cases nobody goes to
---@return integer
function Alerts.waiting()
    local count = 0
    for _, case in pairs(cases) do
        count = count + (case.taken and 0 or 1)
    end
    return count
end

local function send(name, id)
    TriggerServerEvent("raven_police:op", Wire.OP[name], id)
end

local function meters(case)
    return math.floor(#(GetEntityCoords(PlayerPedId()) - vector3(case.x + 0.0, case.y + 0.0, (case.z or 0) + 0.0)))
end

local function hide(id)
    if shown[id] then
        shown[id] = nil
        PoliceScreen.send("alertOver", id)
    end
end

--@ Only runs while there is a card
local function watch()
    if looking then
        return
    end
    looking = true
    CreateThread(function()
        local paused = false
        while next(shown) do
            Wait(LOOK_MS)
            local now, gaps = GetGameTimer(), {}
            for id, till in pairs(shown) do
                if till <= now or not cases[id] then
                    hide(id)
                else
                    gaps[#gaps + 1] = { id, meters(cases[id]) }
                end
            end
            local pause = IsPauseMenuActive() and true or false
            if pause ~= paused then
                paused = pause
                PoliceScreen.send("hidden", paused)
            end
            if #gaps > 0 then
                PoliceScreen.send("alertFar", gaps)
            end
        end
        if paused then
            PoliceScreen.send("hidden", false)
        end
        looking = false
    end)
end

local function show(case)
    if not cards or not Me.may("take") then
        return
    end
    local kind = settings.kinds[case.kind].id
    local kept = Phone.read(kind)
    local off = kept and kept.now or quiet[kind] and OFF or 0
    if off & OFF ~= 0 then
        return
    end
    if rule.sound and off & SILENT == 0 then
        RavenHooks.run("NewCase", kind)
    end
    Phone.buzz(kind)
    if off & HIDDEN ~= 0 then
        return
    end
    shown[case.id] = GetGameTimer() + rule.seconds * 1000
    PoliceScreen.send("alert", {
        id = case.id, n = case.n, kind = case.kind, title = case.title, street = People.street(case.x, case.y, case.z), meters = meters(case), ms = rule.seconds * 1000,
    })
    watch()
end

local function read(row)
    local case = Wire.alert.unpack(row)
    return settings.kinds[case.kind] and case or nil
end

local function forget()
    cases, mine = {}, nil
    for id in pairs(shown) do
        hide(id)
    end
end

--@ The number keys belong to the bag otherwise
local function bag(on)
    if GetResourceState("raven_inventory") == "started" then
        pcall(function()
            exports.raven_inventory:block(on)
        end)
    end
end

local function hold()
    CreateThread(function()
        bag(true)
        PoliceScreen.send("holding", true)
        while holding and next(shown) do
            for number, control in ipairs(NUMBERS) do
                DisableControlAction(0, control, true)
                if IsDisabledControlJustPressed(0, control) then
                    for id in pairs(shown) do
                        if cases[id] and cases[id].n == number and not cases[id].taken then
                            send("take", id)
                        end
                    end
                end
            end
            Wait(0)
        end
        holding = false
        --@ Handcuffs may keep it closed
        bag(PoliceCuffsClient.closes("raven_inventory"))
        PoliceScreen.send("holding", false)
    end)
end

if features.board then
    RegisterNetEvent("raven_police:alert", function(row)
        local case = read(row)
        if case then
            cases[case.id] = case
            show(case)
        end
    end)

    RegisterNetEvent("raven_police:open", function(rows)
        cases = {}
        for _, row in ipairs(rows) do
            local case = read(row)
            if case then
                cases[case.id] = case
            end
        end
    end)

    --@ name is false when nobody goes there any more
    RegisterNetEvent("raven_police:taken", function(id, name)
        local case = cases[id]
        if not case then
            return
        end
        case.taken = name or nil
        if name and shown[id] then
            --@ Long enough to read who goes
            shown[id] = math.min(shown[id], GetGameTimer() + 4000)
            PoliceScreen.send("alertTaken", { id = id, name = name })
        elseif not name and mine ~= id then
            show(case)
        end
    end)

    RegisterNetEvent("raven_police:over", function(id)
        cases[id] = nil
        hide(id)
        if mine == id then
            mine = nil
        end
    end)

    RegisterNetEvent("raven_police:mine", function(row)
        local case = row and read(row) or nil
        mine = case and case.id or nil
        if case then
            hide(case.id)
            SetNewWaypoint(case.x + 0.0, case.y + 0.0)
            Config.Hooks.Notify(Config.Locale.case_yours:format(People.street(case.x, case.y, case.z)), "success", "case_yours")
        end
    end)

    if cards then
        Keys.hold("hold", Config.Locale.key_hold, (Config.Alerts or {}).hold, function(down)
            local before = holding
            holding = down and next(shown) ~= nil and not IsPauseMenuActive()
            if holding and not before then
                hold()
            end
        end)
    end

    Me.onChange(function()
        if not Me.may("board") then
            forget()
        end
        hand()
    end)

    Phone.watch(function()
        hand()
        PoliceScreen.send("muted", Alerts.muted())
    end)
end

return Alerts
