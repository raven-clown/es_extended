return function()
    local Jobs = {}
    local jobs = MySQL.query.await("SELECT * FROM jobs")

    for _, v in ipairs(jobs) do
        Jobs[v.name] = v
        Jobs[v.name].grades = {}
    end

    local jobGrades = MySQL.query.await("SELECT * FROM job_grades")

    for _, v in ipairs(jobGrades) do
        if Jobs[v.job_name] then
            Jobs[v.job_name].grades[tostring(v.grade)] = v
        else
            ESX.Trace('error', ("Ignoring job grades for '%s' due to missing job"):format(v.job_name), true)
        end
    end

    for name, v in pairs(Jobs) do
        if next(v.grades) == nil then
            Jobs[name] = nil
            ESX.Trace('error', ("Ignoring job '%s' due to no job grades found"):format(name), true)
        end
    end

    if not Jobs.unemployed then
        Jobs.unemployed = {
            name = "unemployed",
            label = "Unemployed",
            grades = {
                ["0"] = { job_name = "unemployed", grade = 0, name = "unemployed", label = "Unemployed", salary = 200 },
            },
        }
    end

    ESX.Jobs = Jobs
    Core.JobsLoaded = true

    TriggerEvent("esx:jobsRefreshed")
end
