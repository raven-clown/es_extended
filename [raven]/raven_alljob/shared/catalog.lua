local Logic, Points = AllJobLogic, AllJobPoints

local Catalog = {}
AllJobCatalog = Catalog

--@ Everything about the jobs that comes from the config. Server and client build the same one, so the server only
--@ sends what changes: XP, a place in a list, what a gather gave

---@param cfg table Config
---@return table
function Catalog.build(cfg)
    local self = {
        jobs = {},
        list = cfg.Jobs,
        tracks = {},
        order = {},
        levels = Logic.levelsOn(cfg.Levels),
        trunk = cfg.Trunk.enabled ~= false,
        uses = { vip = false, locks = false, trunk = false },
    }
    local setups = {}

    for i = 1, #cfg.Jobs do
        local job = cfg.Jobs[i]
        job.order = i
        job.track = Logic.trackOf(job)
        job.points = Points.build(job, cfg.Spots, cfg.PointMargin)
        self.jobs[job.id] = job
        local track = self.tracks[job.track]
        if not track then
            local def = cfg.Tracks and cfg.Tracks[job.track] or {}
            track = { id = job.track, slot = #self.order + 1, label = def.label or job.label, perks = def.perks, jobs = {} }
            self.tracks[job.track] = track
            self.order[track.slot] = job.track
        end
        track.jobs[#track.jobs + 1] = job.id
        setups[job.id] = Logic.trunkSetup(job, cfg.Trunk)
    end

    function self.setup(job)
        return setups[job.id]
    end

    function self.trackLabel(id)
        local track = self.tracks[id]
        return track and track.label or id
    end

    function self.levelOf(xp)
        return Logic.levelOf(xp, cfg.Levels)
    end

    function self.ladderOf(job)
        return job.perks or self.tracks[job.track].perks or cfg.Perks
    end

    function self.perksOf(job, level)
        return Logic.perks(self.ladderOf(job), level)
    end

    function self.durationOf(job, level)
        return Logic.duration(job.duration, self.perksOf(job, level), cfg.MinDuration)
    end

    for i = 1, #cfg.Jobs do
        local job = cfg.Jobs[i]
        if job.vip then
            self.uses.vip = true
        end
        if job.vip or #Logic.needList(job.needs) > 0 or (self.levels and type(job.requires) == "table" and next(job.requires)) then
            self.uses.locks = true
        end
        if self.trunk and setups[job.id] then
            self.uses.trunk = true
        end
    end

    return self
end

return Catalog
