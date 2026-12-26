--@ The chat of a match, and the reports for the council. The page writes, the server decides who reads it

local Here, Screen, Keys, Window, Wire = BattleHere, BattleScreen, BattleKeys, BattleWindow, BattleWire

local features <const> = Screen.features
if not features.chat and not features.reports then
    return
end

local writing = false

local function write(on)
    if on == writing then
        return
    end
    writing = on
    SetNuiFocus(on, on)
    Screen.send("chat", on)
end

Keys.on("chat", function(down)
    if down and Here.match() and not Window.isOpen() then
        write(true)
    end
end)

--@ { to = one of Wire.TO, or a report as a negative number, text }. Without a text it is only closed
RegisterNUICallback("say", function(data, done)
    done({ ok = true })
    if type(data) ~= "table" then
        return
    end
    if type(data.text) == "string" and data.text ~= "" and math.type(data.to) == "integer" then
        TriggerServerEvent("raven_battleworld:say", data.to, data.text)
    end
    write(false)
end)

local HELP <const> = { stuck = { "stuck" }, pause = { "agree", 1 }, replay = { "agree", 2 } }
RegisterNUICallback("help", function(data, done)
    done({ ok = true })
    local what = HELP[data.what]
    if what and Here.match() then
        Window.ask(what[1], what[2])
    end
    write(false)
end)

--@ name is only there for the council, everybody else has a place
RegisterNetEvent("raven_battleworld:said", function(to, place, text, name)
    if Here.match() then
        Screen.send("said", { to = to, place = place, text = text, name = name })
    end
end)

RegisterNetEvent("raven_battleworld:asked", function(reached)
    Screen.send("asked", reached)
end)

RegisterNetEvent("raven_battleworld:taken", function(name)
    Screen.send("taken", name or false)
end)

RegisterNetEvent("raven_battleworld:unstuck", function()
    Screen.send("unstuck", true)
end)

RegisterNetEvent("raven_battleworld:heads", function(a, b)
    if Here.match() then
        Screen.send("heads", { a, b })
    end
end)

RegisterNetEvent("raven_battleworld:wish", function(what, side, ms)
    if Here.match() then
        Screen.send("wish", { what = what, side = side, ms = ms })
    end
end)

--@ What the council reads

---@return table
local function row(raw)
    return Wire.report.unpack(raw)
end

RegisterNetEvent("raven_battleworld:report", function(raw, ask)
    local report = row(raw)
    Screen.send("report", report)
    if ask and report.code and not Here.seen() then
        Window.offer({ report = report.id, code = report.code }, { report = report.id, code = report.code, name = report.name, text = report.text, round = report.round })
    elseif not report.code or report.by then
        Window.settled(report.id)
    end
end)

RegisterNetEvent("raven_battleworld:reports", function(rows, deaf)
    Screen.send("reports", { rows = Wire.report.unpackAll(rows), deaf = deaf })
end)

local function lineOf(raw)
    return { from = raw[1], name = raw[2], text = raw[3] }
end

RegisterNetEvent("raven_battleworld:lines", function(id, rows)
    local out = {}
    for i, raw in ipairs(rows) do
        out[i] = lineOf(raw)
    end
    Screen.send("lines", { id = id, rows = out })
end)

RegisterNetEvent("raven_battleworld:answer", function(id, from, name, text)
    Screen.send("answer", { id = id, line = lineOf({ from, name, text }) })
end)

RegisterNetEvent("raven_battleworld:deaf", function(on)
    Screen.send("deaf", on)
end)

Here.listen(function(what)
    if what == "leave" or what == "final" then
        write(false)
    end
end)

AddEventHandler("onResourceStop", function(name)
    if name == GetCurrentResourceName() and writing then
        SetNuiFocus(false, false)
    end
end)
