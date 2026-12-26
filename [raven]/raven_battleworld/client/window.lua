BattleWindow = {}

--@ The window with the rooms, and the card that asks somebody to join. The page says what was pressed, the server decides

local Window, Screen, Keys, Wire = BattleWindow, BattleScreen, BattleKeys, BattleWire

--@ open is what the player sees, asked waits for the answer of the server
local open, asked = false, false
--@ { code } of the card, and report when somebody needs the council
local offer = nil
--@ The page an export asked for
local wanted = nil
local VIEWS <const> = { rooms = true, challenge = Screen.features.challenge, schedule = Screen.features.schedule, ranking = Screen.features.ranking, history = Screen.features.history, person = Screen.features.stats }

local function ask(name, ...)
    TriggerServerEvent("raven_battleworld:do", Wire.DO[name], ...)
end

Window.ask = ask

---@return boolean
function Window.isOpen()
    return open
end

---@param view string|nil "rooms", "challenge" for leaders of a gang, "schedule", "ranking", "history" or "person" for the own page
---@return boolean asked the server has the last word
function Window.open(view)
    if view ~= nil and not VIEWS[view] then
        return false
    end
    if open or asked or BattleHere.seen() or BattleHere.stands() or IsPauseMenuActive() or not Config.FrameworkLoaded() then
        return false
    end
    local ok, why = RavenHooks.allow("CanOpen")
    if not ok then
        if why then
            Config.Hooks.Notify(Config.Locale[why] or why, "error", why)
        end
        return false
    end
    asked, wanted = true, view
    SetTimeout(3000, function()
        asked = false
    end)
    TriggerServerEvent("raven_battleworld:open")
    return true
end

function Window.close()
    if not open then
        return
    end
    open = false
    SetNuiFocus(false, false)
    Screen.send("shut")
    TriggerServerEvent("raven_battleworld:shut")
end

local function room(row)
    local entry = Wire.room.unpack(row)
    entry.a, entry.b = Wire.side.unpack(entry.a), Wire.side.unpack(entry.b)
    return entry
end

local function roomsOf(rows)
    local out = {}
    for i, row in ipairs(rows or {}) do
        out[i] = room(row)
    end
    return out
end

local function challengesOf(rows)
    local out = Wire.challenge.unpackAll(rows)
    for _, one in ipairs(out) do
        one.a, one.b = Wire.side.unpack(one.a), Wire.side.unpack(one.b)
    end
    return out
end

RegisterNetEvent("raven_battleworld:window", function(data)
    asked = false
    --@ A match or council mode began while it was on its way, and has the screen now
    if BattleHere.seen() or BattleHere.stands() then
        TriggerServerEvent("raven_battleworld:shut")
        return
    end
    data.rooms, data.view = roomsOf(data.rooms), wanted
    data.challenges = data.challenges and challengesOf(data.challenges) or nil
    open, wanted = true, nil
    SetNuiFocus(true, true)
    Screen.send("window", data)
end)

RegisterNetEvent("raven_battleworld:rooms", function(rows, gone)
    if open then
        Screen.send("rooms", { rows = roomsOf(rows), gone = gone or {} })
    end
end)

RegisterNetEvent("raven_battleworld:crew", function(code, rows, meetings)
    if open then
        Screen.send("crew", { code = code, people = Wire.person.unpackAll(rows), meetings = meetings or {} })
    end
end)

RegisterNetEvent("raven_battleworld:gangs", function(rows)
    local out = {}
    for i, row in ipairs(rows) do
        out[i] = { id = row[1], name = row[2], tag = row[3], color = row[4] or nil, logo = row[5] or nil, online = row[6] }
    end
    Screen.send("gangs", out)
end)

RegisterNetEvent("raven_battleworld:story", function(a, b, story)
    Screen.send("story", { a = a, b = b, story = story and { name = story[1], a = story[2], b = story[3] } or false })
end)

RegisterNetEvent("raven_battleworld:locks", function(sets, log)
    local saved, lines = {}, {}
    for i, set in ipairs(sets) do
        saved[i] = { id = set[1], name = set[2], limits = set[3] }
    end
    for i, line in ipairs(log) do
        local known = nil
        for place, weapon in ipairs(Screen.settings.weapons.list) do
            known = weapon.name == line[2] and place or known
        end
        lines[i] = { name = line[1], weapon = known or false, label = Config.FrameworkWeaponLabel(tostring(line[2])), count = line[3], round = line[4], at = line[5] }
    end
    Screen.send("locks", { sets = saved, log = lines })
end)

RegisterNetEvent("raven_battleworld:joined", function(code)
    if code then
        offer = nil
        Screen.send("ask", false)
    end
    Screen.send("joined", code or false)
end)

RegisterNetEvent("raven_battleworld:created", function(code)
    Screen.send("created", code or false)
end)

RegisterNetEvent("raven_battleworld:plans", function(rows, today, minute, may)
    if not open then
        return
    end
    local out = Wire.plan.unpackAll(rows)
    for _, plan in ipairs(out) do
        plan.a, plan.b = Wire.side.unpack(plan.a), Wire.side.unpack(plan.b)
    end
    Screen.send("plans", { rows = out, today = today, minute = minute, may = may or {} })
end)

RegisterNetEvent("raven_battleworld:challenges", function(rows)
    if open then
        Screen.send("challenges", challengesOf(rows))
    end
end)

RegisterNetEvent("raven_battleworld:challenged", function(ok)
    Screen.send("challenged", ok == true)
end)

RegisterNetEvent("raven_battleworld:planned", function(ok)
    Screen.send("planned", ok == true)
end)

local function drop()
    offer = nil
    Screen.send("ask", false)
end

--@ A card with a key. The next one takes its place
---@param mine table { code, report }
---@param card table what the page shows
function Window.offer(mine, card)
    offer = mine
    card.key, card.seconds = Keys.label("join"), card.seconds or Screen.settings.reports.remind
    Screen.send("ask", card)
    SetTimeout(math.floor(card.seconds * 1000), function()
        if offer == mine then
            drop()
        end
    end)
end

--@ Somebody else has that report
function Window.settled(report)
    if offer and offer.report == report then
        drop()
    end
end

if Screen.features.call or Screen.features.reports then
    RegisterNetEvent("raven_battleworld:ask", function(row)
        Window.offer({ code = row[1] }, { code = row[1], arena = row[2], size = row[3], a = Wire.side.unpack(row[4]), b = Wire.side.unpack(row[5]), seconds = row[6] })
    end)

    Keys.on("join", function(down)
        if down and offer then
            if offer.report then
                ask("claim", offer.report)
            else
                ask("join", offer.code)
            end
            drop()
        end
    end)
end

RegisterNUICallback("shut", function(_, done)
    done({ ok = true })
    Window.close()
end)

--@ { code of Wire.DO, a, b, c }
RegisterNUICallback("do", function(data, done)
    done({ ok = true })
    if type(data) == "table" and Wire.DOES[data[1]] then
        TriggerServerEvent("raven_battleworld:do", data[1], data[2], data[3], data[4])
    end
end)

RegisterNUICallback("create", function(data, done)
    done({ ok = true })
    TriggerServerEvent("raven_battleworld:create", data)
end)

RegisterNUICallback("save", function(data, done)
    done({ ok = true })
    TriggerServerEvent("raven_battleworld:save", data.name, data.limits)
end)

RegisterNUICallback("look", function(data, done)
    done({ ok = Screen.setLook(data.name) })
end)

return Window
