AdminView = {}
local View = AdminView

--@ Builds what the panel gets when it opens. The server sends the role and what changes, everything that is written in
--@ config.general.lua is added here

local roles = AdminPerms.build(Config.Roles)
local list = AdminPerms.list(roles)
local kept = { version = 0 }

--@ Number of the item, weapon, account and job lists the panel already has
function View.version()
    return kept.version
end

function View.open(res, playerId)
    if res.items then
        kept = { version = res.version, items = res.items, weapons = res.weapons, accounts = res.accounts, jobs = res.jobs }
    end
    local role = roles[res.role] or { name = res.role, label = res.role, rank = 0, all = false, perms = {} }
    local limits = Config.Limits
    return {
        ok = true,
        me = { license = res.license, id = playerId, role = res.role, label = role.label, rank = role.rank, all = role.all, perms = role.perms },
        roles = list,
        items = kept.items or {},
        weapons = kept.weapons or {},
        accounts = kept.accounts or {},
        jobs = kept.jobs or {},
        reasons = Config.Reasons,
        maxDays = Config.Bans.MaxDays,
        limits = {
            items = limits.Items, money = limits.Money, ammo = limits.Ammo, players = limits.Players, vehicles = limits.Vehicles,
            days = limits.VehicleDays, radius = limits.Radius, sweep = limits.SweepRadius or 300,
        },
        dimensions = res.dimensions,
        myBucket = res.myBucket,
        boxes = res.boxes,
        images = Config.ItemImages,
        world = res.world,
        tools = res.tools,
        noclipKey = Config.NoClipKey,
        announceSeconds = Config.AnnounceSeconds,
        duty = res.duty,
        now = res.now,
        counts = res.counts,
    }
end

return View
