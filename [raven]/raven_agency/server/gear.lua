AgencyGear = {}

--@ Items for the time on duty. What somebody got is written into the row of their character, the same one their bag is saved in, so after a
--@ crash both are there or neither. What does not come back is not given again right away

local Gear, People, Shifts = AgencyGear, AgencyPeople, AgencyShifts

local on <const>, again <const> = People.book.features.gear, People.book.settings.gear.again

local function give(shift)
    local agency, player = People.agency(shift.agency), Config.FrameworkPlayer(shift.playerId)
    if not agency or not agency.gear or not player then
        return
    end
    local owed, now, short = player.owed(), os.time(), false
    for _, entry in ipairs(agency.gear) do
        local before = owed[entry.item]
        if before and now - before[2] >= again then
            before = nil
        end
        local want = AgencyRules.gear(entry.count, before, now, again)
        local got = want > 0 and player.give(entry.item, want) or 0
        short = short or got < want
        if got > 0 then
            owed[entry.item] = { (before and before[1] or 0) + got, before and before[2] or now }
        end
    end
    player.setOwed(owed)
    if short then
        Config.FrameworkNotify(shift.playerId, "gear_full", "error")
    end
end

local function back(playerId)
    local player = Config.FrameworkPlayer(playerId, true)
    local owed = player and player.owed() or {}
    if not next(owed) then
        return
    end
    local left = {}
    for item, entry in pairs(owed) do
        local count = math.min(entry[1], player.count(item))
        local rest = entry[1] - (count > 0 and player.take(item, count) or 0)
        if rest > 0 then
            left[item] = { rest, entry[2] }
        end
    end
    player.setOwed(left)
end

--@ The server crashed while they were on duty, or the feature was turned off, and they still have it
function Gear.join(playerId)
    local person = People.of(playerId)
    if person and not (on and Shifts.of(person.identifier)) then
        back(playerId)
    end
end

--@ Names what is in the config and no item of the framework
function Gear.check()
    for _, name in ipairs(on and People.book.settings.order or {}) do
        for _, entry in ipairs(People.book.settings.agencies[name].gear or {}) do
            if not Config.FrameworkHasItem(entry.item) then
                Console.warning("config", "the gear of %s has the item %s, which does not exist", name, entry.item)
            end
        end
    end
end

if on then
    Shifts.on("started", give)
    Shifts.on("ended", function(shift)
        back(shift.playerId)
    end)
end

return Gear
