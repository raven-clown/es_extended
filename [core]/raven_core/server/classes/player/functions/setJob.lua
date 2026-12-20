---@param self table
---@param newJob string
---@param grade string|number
---@param onDuty? boolean nil keeps the current duty state when the job stays the same
return function(self, newJob, grade, onDuty)
    grade = tostring(grade)
    local lastJob = self.job

    if not ESX.DoesJobExist(newJob, grade) then
        return ESX.Trace('warn', ("Ignoring invalid ^5.setJob()^7 usage for ID: ^5%s^7, Job: ^5%s^7"):format(self.source, newJob), true)
    end

    local jobObject, gradeObject = ESX.Jobs[newJob], ESX.Jobs[newJob].grades[grade]

    if not Core.HasDuty(newJob) then
        onDuty = true
    elseif type(onDuty) ~= "boolean" then
        if lastJob.name == newJob then
            onDuty = lastJob.onDuty ~= false
        else
            onDuty = Config.Duty.StartOnDuty == true
        end
    end

    self.job = {
        id = jobObject.id,
        name = jobObject.name,
        label = jobObject.label,

        grade = tonumber(grade) or 0,
        grade_name = gradeObject.name,
        grade_label = gradeObject.label,
        grade_salary = gradeObject.salary,
        onDuty = onDuty,
    }
    TriggerEvent("esx:playerDataChanged", self.source, "job")

    if lastJob.name ~= self.job.name then
        Core.RemovePlayerFromJob(lastJob.name, self)
        Core.AddPlayerToJob(self.job.name, self)
    end

    if Config.Duty and Config.Duty.Persist then
        self.metadata.onDuty = Core.HasDuty(newJob) and onDuty or nil
    end

    Core.MarkPlayerDirty(self.source)
    TriggerEvent("esx:setJob", self.source, self.job, lastJob)
    self.triggerEvent("esx:setJob", self.job, lastJob)
    if lastJob.name ~= self.job.name or lastJob.grade ~= self.job.grade then
        Player(self.source).state:set("job", { name = self.job.name, grade = self.job.grade }, true)
    end

    if lastJob.name ~= self.job.name or (lastJob.onDuty ~= false) ~= onDuty then
        TriggerEvent("esx:setDuty", self.source, onDuty, self.job)
    end
end
