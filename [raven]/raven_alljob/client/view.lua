local Logic, Points, Wire = AllJobLogic, AllJobPoints, AllJobWire

local View = {}
AllJobView = View

--@ Turns the numbers of the server into what the board and the HUD show

---@param catalog table
---@param label fun(item: string): string
---@param cfg table Config
function View.new(catalog, label, cfg)
    local self = {}

    function self.progress(xp, gathered)
        local level, into, need = catalog.levelOf(xp)
        return { level = level, into = into, need = need, max = need == 0, gathered = gathered or 0 }
    end

    function self.reasons(job, packed)
        return Wire.readReasons(catalog, job, packed, label)
    end

    --@ XP decides the rest: level, perks and gather time
    function self.work(job, xp, gathered)
        local p = self.progress(xp, gathered)
        return { progress = p, perks = catalog.perksOf(job, p.level), duration = catalog.durationOf(job, p.level) }
    end

    function self.session(job, xp, gathered)
        local setup = catalog.setup(job)
        local data = self.work(job, xp, gathered)
        data.id = job.id
        data.label = job.label
        data.trackLabel = catalog.trackLabel(job.track)
        data.item = job.item
        data.itemLabel = label(job.item)
        data.levels = catalog.levels
        data.trunkOn = catalog.trunk and setup ~= nil
        data.nearby = data.trunkOn and setup.nearby == true
        return data
    end

    local function row(job, entry, data)
        local slot = catalog.tracks[job.track].slot
        local work = self.work(job, data.xp[slot * 2 - 1] or 0, data.xp[slot * 2] or 0)
        local setup = catalog.setup(job)
        local trunk = data.trunk == true and setup ~= nil
        local bonus = job.bonus and job.bonus[1] and job.bonus[1].item or nil
        return {
            id = job.id,
            label = job.label,
            icon = job.icon,
            track = job.track,
            trackLabel = catalog.trackLabel(job.track),
            shared = #catalog.tracks[job.track].jobs > 1,
            item = job.item,
            itemLabel = label(job.item),
            bonus = bonus,
            bonusLabel = bonus and label(bonus),
            level = work.progress.level,
            into = work.progress.into,
            need = work.progress.need,
            max = work.progress.max,
            gathered = work.progress.gathered,
            locked = entry[2] and #entry[2] > 0 or false,
            reasons = self.reasons(job, entry[2]),
            vip = job.vip == true,
            trunk = trunk,
            trunkMode = trunk and setup.mode or nil,
            cars = entry[3] and Wire.car.unpackAll(entry[3]) or nil,
            picked = entry[4] or nil,
            secret = job.secret == true,
            duration = work.duration,
            perks = work.perks,
            ladder = catalog.ladderOf(job),
            spots = Points.spots(job, cfg.Spots),
        }
    end

    --@ data = { jobs = { { place, reasons, cars, picked } }, xp = { xp, gathered, xp, gathered, ... by track }, vip, trunk, current }
    function self.board(data)
        local rows = {}
        for i = 1, #data.jobs do
            local entry = data.jobs[i]
            local job = catalog.list[entry[1]]
            if job then
                rows[#rows + 1] = row(job, entry, data)
            end
        end
        local current = data.current and catalog.list[data.current]
        return {
            jobs = rows,
            vip = data.vip == true,
            maxLevel = cfg.Levels.max,
            levels = catalog.levels,
            trunkOn = catalog.uses.trunk,
            usesVip = catalog.uses.vip,
            usesLocks = catalog.uses.locks,
            current = current and current.id or nil,
        }
    end

    --@ { spot, wait, spot, wait } of the spots that still grow back. The others are ready
    function self.waits(packed)
        local out = {}
        for i = 1, #(packed or {}), 2 do
            out[packed[i]] = packed[i + 1]
        end
        return out
    end

    --@ XP before and after a gather tells whether a level was reached
    function self.leveled(before, after)
        return (Logic.levelOf(after, cfg.Levels)) > (Logic.levelOf(before, cfg.Levels))
    end

    return self
end

return View
