--@ History, rankings and the page of one person. The page asks, the server answers, and here the numbers get their names back

local Screen, Window, Wire = BattleScreen, BattleWindow, BattleWire

local features <const> = Screen.features

--@ Gangs of an answer by their id, as text so it never becomes a list on its way
local function gangsOf(rows)
    local out = {}
    for _, row in ipairs(rows or {}) do
        local side = Wire.side.unpack(row)
        out[tostring(side.id)] = side
    end
    return out
end

local function past(row)
    local match = Wire.past.unpack(row)
    match.a, match.b = Wire.side.unpack(match.a), Wire.side.unpack(match.b)
    return match
end

--@ Names of weapons that are not in the config any more travel as they are, and only this side knows what they are called
local function labels()
    local names = {}
    return names, function(weapon)
        if type(weapon) == "string" then
            names[weapon] = Config.FrameworkWeaponLabel(weapon)
        end
    end
end

local READ <const> = {
    history = function(data)
        for i, row in ipairs(data.rows) do
            data.rows[i] = past(row)
        end
    end,
    match = function(data, see)
        data.match, data.people = past(data.match), Wire.played.unpackAll(data.people)
        for _, person in ipairs(data.people) do
            for _, arm in ipairs(person.arms or {}) do
                see(arm[1])
            end
        end
    end,
    gangs = function(data)
        data.rows, data.gangs = Wire.gang.unpackAll(data.rows), gangsOf(data.gangs)
    end,
    players = function(data, see)
        data.rows, data.gangs = Wire.ranked.unpackAll(data.rows), gangsOf(data.gangs)
        for _, row in ipairs(data.rows) do
            see(row.weapon)
        end
    end,
    weapons = function(data, see)
        for _, row in ipairs(data.rows) do
            see(row[1])
        end
    end,
    weapon = function(data, see)
        see(data.weapon)
        data.rows, data.gangs = Wire.user.unpackAll(data.rows), gangsOf(data.gangs)
    end,
    person = function(data, see)
        data.gang = data.gang and Wire.side.unpack(data.gang) or false
        data.line, data.arms = Wire.point.unpackAll(data.line), Wire.arm.unpackAll(data.arms)
        for _, match in ipairs(data.line) do
            match.other = Wire.side.unpack(match.other)
            for _, arm in ipairs(match.arms or {}) do
                see(arm[1])
            end
        end
        for _, arm in ipairs(data.arms) do
            see(arm.weapon)
        end
        see(data.foes.weapon and data.foes.weapon[1])
    end,
}

if features.history or features.ranking or features.stats then
    RegisterNetEvent("raven_battleworld:found", function(kind, number, data)
        local name = Wire.FINDS[kind]
        if not name or not Window.isOpen() then
            return
        end
        if data then
            local names, see = labels()
            READ[name](data, see)
            data.names = names
        end
        Screen.send("found", { kind = name, number = number, data = data or false })
    end)

    --@ { kind, number, args = up to three }
    RegisterNUICallback("find", function(data, done)
        done({ ok = true })
        local kind = type(data) == "table" and Wire.FIND[data.kind]
        if kind and Window.isOpen() then
            local args = type(data.args) == "table" and data.args or {}
            TriggerServerEvent("raven_battleworld:find", kind, data.number, args[1], args[2], args[3])
        end
    end)
end

if features.results then
    RegisterNetEvent("raven_battleworld:amended", function(code, ok)
        Screen.send("amended", { code = code, ok = ok == true })
    end)

    RegisterNUICallback("amend", function(data, done)
        done({ ok = true })
        if type(data) == "table" and Window.isOpen() then
            TriggerServerEvent("raven_battleworld:amend", data.code, data.a, data.b, data.reason)
        end
    end)
end
