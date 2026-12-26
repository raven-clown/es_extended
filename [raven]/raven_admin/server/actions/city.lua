local Core, A = AdminCore, AdminActions
local Input, Staff, Players, Store = AdminInput, AdminStaff, AdminPlayers, AdminStore
local fail = Core.fail

local MAX_BILL <const> = 9007199254740991

--@ here = only for a character who is in the game, others = not on their own character
local DO <const> = {
    uncuff = { part = "police", perm = "city.free", here = true, title = "Handcuffs off" },
    jail = { part = "police", perm = "city.free", others = true, title = "Let out of jail" },
    service = { part = "service", perm = "city.free", others = true, title = "End community service" },
    hold = { part = "hold", perm = "city.free", here = true, title = "End carrying" },
    match = { part = "match", perm = "city.free", here = true, title = "Take out of a match" },
    bill = { part = "bills", perm = "city.bills", others = true, title = "Cancel a bill" },
    bills = { part = "bills", perm = "city.bills", others = true, title = "Clear all bills" },
}

local function part(name)
    local found = Config.CityParts and Config.CityParts[name]
    if not found or Config.City == false or type(Config.City) == "table" and Config.City[name] == false then
        return nil
    end
    local ok, runs = pcall(found.running)
    return ok and runs and found or nil
end

function Core.city()
    for name in pairs(Config.CityParts or {}) do
        if part(name) then
            return true
        end
    end
    return false
end

local function whoOf(license, identifier)
    local src = Core.online(license)
    if src and Players.identifier(src) ~= identifier then
        src = nil
    end
    local player = src and Config.FrameworkPlayer(src)
    return { identifier = identifier, src = src, job = player and player.job and player.job.name or nil }
end

local function read(who)
    local out = {}
    for name in pairs(Config.CityParts) do
        local found = part(name)
        if found then
            local ok, value = pcall(found.read, who)
            if ok then
                out[name] = type(value) == "table" and value or {}
            else
                Console.error("city", "%s of %s could not be read: %s", name, who.identifier, tostring(value))
                out[name] = { failed = true }
            end
        end
    end
    return out
end

A.city = { perm = "city", run = function(ctx, p)
    local license = Input.license(p.license)
    if not license or not Store.owns(license, p.identifier) then
        return fail("bad")
    end
    if not Core.online(license) and not Staff.can(ctx.role, "players.offline") then
        return fail("denied")
    end
    return { ok = true, city = read(whoOf(license, p.identifier)) }
end }

local function has(who, bill)
    local ok, value = pcall(part("bills").read, who)
    for _, row in ipairs(ok and value.open or {}) do
        if row.id == bill then
            return row
        end
    end
end

A.cityDo = { perm = "city", run = function(ctx, p)
    local act = type(p.act) == "string" and DO[p.act]
    if not act then
        return fail("bad")
    end
    if not Staff.can(ctx.role, act.perm) then
        return fail("denied")
    end
    local license, src, err = Core.reach(ctx, p.license, not act.others)
    if not license then
        return fail(err)
    end
    if not Store.owns(license, p.identifier) then
        return fail("bad")
    end
    if not src and not Staff.can(ctx.role, "players.offline") then
        return fail("denied")
    end
    local found = part(act.part)
    local run = found and found.act and found.act[p.act]
    if not run then
        return fail("city_off")
    end
    local who = whoOf(license, p.identifier)
    if act.here and not who.src then
        return fail("offline")
    end
    local bill, row = nil, nil
    if p.act == "bill" then
        bill = Input.count(p.bill, MAX_BILL)
        row = bill and has(who, bill)
        if not row then
            return fail("city_gone")
        end
    end
    local ok, why = run(who, Locale.CityReason or "Staff decision", bill)
    local waits = why == "waits"
    if ok ~= true and not waits then
        return fail(why == "poor" and "city_poor" or "city_gone")
    end
    local about = row and ("Bill %d, %s left to pay"):format(bill, tostring(row.owed)) or p.identifier
    Core.log(ctx, "city_" .. p.act, act.title, waits and about .. ", the money is still on its way back" or about, who.src or p.identifier, nil, nil, bill and { "bill:" .. bill } or nil)
    return { ok = true, city = read(who), waits = waits or nil }
end }
