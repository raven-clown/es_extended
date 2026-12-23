SquadBook = {}

--@ The squads of the config with every field filled in. Both sides read the same files, so a squad travels as its number

local HEADINGS <const> = { arrow = true, cone = true, rotate = true }
local SHOWS <const> = { both = true, map = true, radar = true }

local function with(base, change)
    local out = {}
    for key, value in pairs(base or {}) do
        out[key] = value
    end
    for key, value in pairs(type(change) == "table" and change or {}) do
        out[key] = value
    end
    return out
end

--@ { "ambulance", police = 2 } becomes { ambulance = 0, police = 2 }
local function lowest(list)
    if type(list) == "string" then
        return { [list] = 0 }
    end
    local out = {}
    for key, value in pairs(type(list) == "table" and list or {}) do
        if type(key) == "string" then
            out[key] = tonumber(value) or 0
        elseif type(value) == "string" then
            out[value] = 0
        end
    end
    return out
end

local function readRule(rule)
    if type(rule) ~= "table" then
        return rule == true
    end
    return { jobs = lowest(rule.jobs), groups = lowest(rule.groups), squads = lowest(rule.squads), duty = rule.duty == true }
end

--@ on is the set of squads the player is a member of, only viewers are asked with it
---@return boolean
function SquadBook.fits(rule, person, on)
    if not person or not rule then
        return false
    end
    if type(rule) ~= "table" then
        return true
    end
    if rule.duty and not person.onDuty then
        return false
    end
    if person.group and rule.groups[person.group] then
        return true
    end
    local grade = person.job and rule.jobs[person.job]
    if grade and (tonumber(person.grade) or 0) >= grade then
        return true
    end
    for name in pairs(on and rule.squads or {}) do
        if on[name] then
            return true
        end
    end
    return false
end

---@return table book { list, byName }, string[] problems
function SquadBook.read(config)
    local book, problems = { list = {}, byName = {} }, {}
    local names = {}
    for name in pairs(config.Squads or {}) do
        names[#names + 1] = tostring(name)
    end
    table.sort(names)

    local function problem(text, ...)
        problems[#problems + 1] = text:format(...)
    end

    for i = 1, #names do
        local name = names[i]
        local entry = config.Squads[name]
        if type(entry) ~= "table" then
            problem("%s is not a table and is left out", name)
        else
            local squad = {
                name = name,
                number = #book.list + 1,
                label = tostring(entry.label or ""),
                showName = entry.name ~= false,
                members = readRule(entry.members),
                viewers = readRule(entry.viewers),
                seeEachOther = entry.seeEachOther ~= false,
                priority = tonumber(entry.priority) or 0,
                update = math.max(200, tonumber(entry.update) or tonumber(config.Update) or 1000),
                blip = with(config.Blip, entry.blip),
            }
            --@ A squad that changes one picture keeps the others
            squad.blip.sprites = with((config.Blip or {}).sprites, entry.blip and entry.blip.sprites)
            local dead = with(config.Dead, entry.dead)
            squad.dead = with(squad.blip, dead)
            squad.deadShown = dead.show ~= false
            --@ show of a dead member says yes or no, where the blip stands is the one of the squad
            squad.dead.show = squad.blip.show
            for _, look in ipairs({ squad.blip, squad.dead }) do
                if look.heading and not HEADINGS[look.heading] then
                    problem("%s has the unknown heading \"%s\"", name, tostring(look.heading))
                    look.heading = false
                end
                if not SHOWS[look.show] then
                    problem("%s has the unknown show \"%s\"", name, tostring(look.show))
                    look.show = "both"
                end
            end
            if type(squad.members) == "table" and next(squad.members.squads) then
                problem("%s has squads in members, only viewers can have them", name)
            end
            book.list[#book.list + 1] = squad
            book.byName[name] = squad
        end
    end

    for _, squad in ipairs(book.list) do
        for other in pairs(type(squad.viewers) == "table" and squad.viewers.squads or {}) do
            if not book.byName[other] then
                problem("%s shows itself to %s, which is no squad of the config", squad.name, other)
            end
        end
    end
    return book, problems
end

--@ A squad a script made while the server runs: one of the config with another label, color and name
---@return table
function SquadBook.like(base, name, number, options)
    local squad = with(base)
    squad.name, squad.number = name, number
    squad.members, squad.viewers = false, false
    squad.label = type(options.label) == "string" and options.label or base.label
    local color = math.tointeger(tonumber(options.color))
    if color then
        squad.blip = with(base.blip, { color = color })
        --@ A color of its own for members who are down stays
        squad.dead = with(base.dead, base.dead.color == base.blip.color and { color = color } or nil)
    end
    return squad
end

return SquadBook
