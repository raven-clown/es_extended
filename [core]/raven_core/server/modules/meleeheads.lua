local settings <const> = Config.AntiCheat or {}
local melee <const> = settings.Melee or {}

local function switch(value, default)
    if value == nil then
        value = default
    end

    if value == true then
        return { Enabled = true }
    end

    return type(value) == "table" and (value.Enabled == true or default and value.Enabled == nil) and value or nil
end

local heads <const> = switch(melee.Heads, false)

if settings.Enabled == false or melee.Enabled == false or not heads then
    return
end

local function number(section, name, default, least)
    local value = section[1] and section[1][name]

    if value == nil then
        return default
    end

    if type(value) ~= "number" or value < least then
        Console.warning("anticheat", "Melee.Heads.%s.%s takes a number from %s, %s is used", section[2], name, least, default)
        return default
    end

    return value
end

local never <const> = { switch(heads.Never, true), "Never" }
local wide <const> = { switch(heads.Wide, true), "Wide" }
local often <const> = { switch(heads.Often, true), "Often" }

local EXPECTED <const> = number(never, "Expected", 12, 5)
local SHARE <const> = number(never, "Share", 0.1, 0)
--@ What the hits of one attacker can add to Expected, so it takes that many of them
local EACH <const> = EXPECTED / number(never, "Attackers", 3, 2)
local ANGLE <const> = number(wide, "Angle", 60, 1)
local DISTANCE <const> = number(wide, "Distance", 2.5, 0.5)
local BATCH <const> = number(wide, "Heads", 30, 10)
local LEAST = number(wide, "Least", 10, 3)
local FACTOR <const> = number(wide, "Factor", 3, 1)

if LEAST > BATCH then
    Console.warning("anticheat", "Melee.Heads.Wide.Least can not be over Heads, %s is used", BATCH)
    LEAST = BATCH
end

local HITS <const> = number(often, "Hits", 100, 30)
local VICTIMS = number(often, "Victims", 4, 2)
local FEWER <const> = number(often, "Factor", 4, 1)

if VICTIMS > HITS then
    Console.warning("anticheat", "Melee.Heads.Often.Victims can not be over Hits, %s is used", HITS)
    VICTIMS = HITS
end

--@ Hits on one player that count, more is not a fight but somebody who stands still for a friend
local ONE <const> = math.ceil(HITS / VICTIMS)
--@ With fewer expected than this it is luck where others hit nearly only the head too
local BODY <const> = 10
--@ Milliseconds after which the numbers of a player are forgotten, twice that at most
local KEEP <const> = 6 * 3600000
--@ One swing can be sent more than once
local SWING <const> = 200
--@ Further than any melee hit, meleeReach is there for those
local FURTHEST <const> = 10.0
--@ Nobody makes up more than this part of what is normal
local PART <const> = 5
local DEAD <const> = (settings.Movement or {}).DeadHealth or 0

local parts <const>, weapons <const> = {}, Core.MeleeWeapons

for _, part in ipairs(type(heads.Parts) == "table" and heads.Parts or { heads.Parts == nil and 20 or heads.Parts }) do
    if math.type(part) == "integer" and part >= 0 and part <= 255 then
        parts[part] = true
    else
        Console.warning("anticheat", "Melee.Heads.Parts takes numbers from 0 to 255, %s does not fit", tostring(part))
    end
end

local function buckets(count)
    local list = {}

    for i = 1, count do
        list[i] = { 0, 0 }
    end

    return list
end

--@ Every bucket is { hits, hits on the head }. 30 degrees each for angle and side, half a meter each for distance
local stats <const> = { hits = 0, heads = 0, parts = {}, angle = buckets(6), side = buckets(6), distance = buckets(8) }
--@ What is normal, by weapon: head hits among all hits taken, wide ones among the head hits, and hits on the rest of the body among all hits made
local onHead <const> = { withoutTop = true, least = number(never, "Baseline", 300, 50), weapons = {} }
local fromWide <const> = { least = number(wide, "Baseline", 100, 20), weapons = {} }
local onBody <const> = { withoutTop = true, ownHits = true, least = number(often, "Baseline", 300, 50), weapons = {} }
local lastSwing <const>, licenses <const> = {}, {}

local function keeper()
    return { new = {}, old = {}, since = GetGameTimer() }
end

--@ By license, so coming back does not start them over
local attackers <const>, aimers <const>, victims <const> = keeper(), keeper(), keeper()

local function recall(kept, license)
    local now <const> = GetGameTimer()

    if now - kept.since > KEEP then
        kept.old, kept.new, kept.since = kept.new, {}, now
    end

    local entry <const> = kept.new[license] or kept.old[license]

    kept.new[license], kept.old[license] = entry, nil

    return entry
end

--@ Coming back must not make somebody a new player
local function licenseOf(playerId)
    local license = licenses[playerId]

    if not license then
        license = GetPlayerIdentifierByType(tostring(playerId), "license") or ("id:%s"):format(playerId)
        licenses[playerId] = license
    end

    return license
end

---@param giver string whose game sent the hit
---@param owner string who is compared with the others later
local function learn(normal, weapon, giver, owner, yes)
    local entry = normal.weapons[weapon]

    if not entry then
        entry = { count = 0, yes = 0, given = {}, own = {} }
        normal.weapons[weapon] = entry
    end

    local given = entry.given[giver]

    if not given then
        given = { count = 0, yes = 0 }
        entry.given[giver] = given
    elseif given.count >= normal.least / PART then
        return
    end

    local own = entry.own[owner]

    if not own then
        own = { count = 0, yes = 0 }
        entry.own[owner] = own
    end

    local add <const> = yes and 1 or 0

    given.count, given.yes = given.count + 1, given.yes + add
    entry.count, entry.yes = entry.count + 1, entry.yes + add
    own.count, own.yes = own.count + 1, own.yes + add

    if given == entry.top then
        return
    end

    if not entry.top or given.yes > entry.top.yes then
        entry.top, entry.second = given, entry.top
    elseif not entry.second or given.yes > entry.second.yes then
        entry.second = given
    end
end

---@return number? share of the others, nil while there are too few hits of them
local function shareOfOthers(normal, weapon, owner)
    local entry <const> = normal.weapons[weapon]

    if not entry then
        return nil
    end

    local own <const> = entry.own[owner]
    local count, yes = entry.count - (own and own.count or 0), entry.yes - (own and own.yes or 0)

    if count < normal.least then
        return nil
    end

    --@ Whoever sent the most of them is left out, one player could make them look normal where they are rare
    if normal.withoutTop then
        local top = entry.top

        --@ The hits of the owner are gone already
        if normal.ownHits and top == entry.given[owner] then
            top = entry.second
        end

        count, yes = count - top.count, math.max(0, yes - top.yes)
    end

    return yes / count
end

local function report(playerId, reason, detail)
    if settings.ExemptAdmins == false or not Core.IsPlayerAdmin(playerId) then
        Core.Report(playerId, reason, ("%s, ping %d"):format(detail, GetPlayerPing(playerId)))
    end
end

local function noteAttacker(playerId, weapon, far)
    local license <const> = licenseOf(playerId)
    local share <const> = shareOfOthers(fromWide, weapon, license)

    if not share then
        return
    end

    local entry = recall(attackers, license)

    if not entry then
        entry = { count = 0, wide = 0, expected = 0.0 }
        attackers.new[license] = entry
    end

    entry.count, entry.wide, entry.expected = entry.count + 1, entry.wide + (far and 1 or 0), entry.expected + share

    if entry.count < BATCH then
        return
    end

    attackers.new[license] = nil

    if entry.wide >= LEAST and entry.wide >= entry.expected * FACTOR then
        report(playerId, "headWide", ("%d of %d melee head hits from over %.0f degrees or %.1f m, %.1f expected"):format(entry.wide, entry.count, ANGLE, DISTANCE, entry.expected))
    end
end

local function noteAim(playerId, victim, weapon, head)
    local license <const> = licenseOf(playerId)
    local share <const> = shareOfOthers(onBody, weapon, license)

    if not share then
        return
    end

    local entry = recall(aimers, license)

    if not entry then
        entry = { hits = 0, body = 0, expected = 0.0, victims = 0, on = {} }
        aimers.new[license] = entry
    end

    local on <const> = entry.on[victim] or 0

    if on >= ONE then
        return
    end

    entry.on[victim], entry.victims = on + 1, entry.victims + (on == 0 and 1 or 0)
    entry.hits, entry.body, entry.expected = entry.hits + 1, entry.body + (head and 0 or 1), entry.expected + share

    if entry.hits < HITS or entry.victims < VICTIMS then
        return
    end

    aimers.new[license] = nil

    if entry.expected >= BODY and entry.body * FEWER <= entry.expected then
        report(playerId, "headOften", ("%d of %d melee hits on %d players on the head, %.0f expected"):format(entry.hits - entry.body, entry.hits, entry.victims, entry.hits - entry.expected))
    end
end

local function noteVictim(playerId, attacker, weapon, head)
    local license <const> = licenseOf(playerId)
    local share <const> = shareOfOthers(onHead, weapon, license)

    if not share or share == 0 then
        return
    end

    local entry = recall(victims, license)

    if not entry then
        entry = { hits = 0, heads = 0, expected = 0.0, attackers = 0, by = {} }
        victims.new[license] = entry
    end

    local by <const> = entry.by[attacker] or 0.0

    if by >= EACH then
        return
    end

    entry.attackers = entry.attackers + (by == 0.0 and 1 or 0)
    local add <const> = math.min(share, EACH - by)

    entry.by[attacker] = by + add
    entry.hits, entry.heads, entry.expected = entry.hits + 1, entry.heads + (head and 1 or 0), entry.expected + add

    --@ Added up in another order than by attacker, so the last digits differ
    if entry.expected < EXPECTED - 0.000001 then
        return
    end

    victims.new[license] = nil

    if entry.heads <= entry.expected * SHARE then
        report(playerId, "headNever", ("%d of %d melee hits of %d players on the head, %.0f expected"):format(entry.heads, entry.hits, entry.attackers, entry.expected))
    end
end

local function note(list, index, head)
    local bucket <const> = list[math.min(index, #list)]

    bucket[1], bucket[2] = bucket[1] + 1, bucket[2] + (head and 1 or 0)
end

---@return number degrees 0 when the ped looks at the point, 180 when it looks away
local function turnedFrom(ped, dx, dy)
    local off <const> = (math.deg(math.atan(-dx, dy)) - GetEntityHeading(ped)) % 360

    return off > 180 and 360 - off or off
end

local function onFoot(ped)
    return GetVehiclePedIsIn(ped, false) == 0 and GetEntityAttachedTo(ped) == 0
end

AddEventHandler("weaponDamageEvent", function(sender, data)
    sender = tonumber(sender)

    if not sender or type(data) ~= "table" or data.canceled or (data.overrideDefaultDamage and data.weaponDamage == 0) then
        return
    end

    local weapon = type(data.weaponType) == "number" and math.tointeger(data.weaponType)
    local part <const> = type(data.hitComponent) == "number" and math.tointeger(data.hitComponent)

    weapon = weapon and weapons[weapon & 0xFFFFFFFF]

    if not weapon or not part or part < 0 or part > 255 then
        return
    end

    local now <const> = GetGameTimer()

    if lastSwing[sender] and now - lastSwing[sender] < SWING then
        return
    end

    local ped <const>, target <const> = GetPlayerPed(sender), Core.HitEntity(data)

    if ped == 0 or target == 0 or not DoesEntityExist(target) or not IsPedAPlayer(target) or GetEntityHealth(target) <= DEAD then
        return
    end

    local victim <const> = NetworkGetEntityOwner(target)

    if not victim or victim <= 0 or victim == sender or not onFoot(ped) or not onFoot(target)
        or Core.IsAntiCheatExempt(sender, "melee", now) or Core.IsAntiCheatExempt(victim, "melee", now) then
        return
    end

    local from <const>, to <const> = GetEntityCoords(ped), GetEntityCoords(target)
    local dx <const>, dy <const>, dz <const> = to.x - from.x, to.y - from.y, to.z - from.z
    local gap <const> = math.sqrt(dx * dx + dy * dy + dz * dz)

    if gap > FURTHEST then
        return
    end

    lastSwing[sender] = now

    local angle <const> = turnedFrom(ped, dx, dy)
    local head <const> = parts[part] == true
    local far <const> = angle > ANGLE or gap > DISTANCE
    local attacker <const> = licenseOf(sender)

    stats.hits, stats.heads = stats.hits + 1, stats.heads + (head and 1 or 0)
    stats.parts[part] = (stats.parts[part] or 0) + 1
    note(stats.angle, angle // 30 + 1, head)
    note(stats.side, turnedFrom(target, -dx, -dy) // 30 + 1, head)
    note(stats.distance, gap // 0.5 + 1, head)

    if head and wide[1] then
        learn(fromWide, weapon, attacker, attacker, far)
        noteAttacker(sender, weapon, far)
    end

    if often[1] then
        learn(onBody, weapon, attacker, attacker, not head)
        noteAim(sender, licenseOf(victim), weapon, head)
    end

    if never[1] then
        learn(onHead, weapon, attacker, licenseOf(victim), head)
        noteVictim(victim, attacker, weapon, head)
    end
end)

AddEventHandler("playerDropped", function()
    lastSwing[source], licenses[source] = nil, nil
end)

exports("getMeleeStats", function()
    return stats
end)

local function percent(part, whole)
    return whole > 0 and part * 100 / whole or 0
end

local function printBuckets(list, name, span, step, last)
    for i = 1, #list do
        local hits <const> = list[i][1]

        if hits > 0 then
            local where <const> = i == #list and last or span:format((i - 1) * step, i * step)

            Console.reply("%s %s: %d hits, %.0f%% on the head", name, where, hits, percent(list[i][2], hits))
        end
    end
end

RegisterCommand("meleestats", function(playerId)
    if playerId ~= 0 then
        return
    end

    if stats.hits == 0 then
        Console.reply("No melee hits between players yet")
        return
    end

    Console.reply("%d melee hits between players, %d on the head (%.0f%%)", stats.hits, stats.heads, percent(stats.heads, stats.hits))
    printBuckets(stats.angle, "Attacker turned away", "%d to %d degrees", 30)
    printBuckets(stats.side, "Victim turned away", "%d to %d degrees", 30)
    printBuckets(stats.distance, "Distance", "%.1f to %.1f m", 0.5, "3.5 m or more")

    local list = {}

    for part in pairs(stats.parts) do
        list[#list + 1] = part
    end

    table.sort(list)

    for _, part in ipairs(list) do
        Console.reply("Body part %d: %d hits (%.0f%%)", part, stats.parts[part], percent(stats.parts[part], stats.hits))
    end
end, true)
