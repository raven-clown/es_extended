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
            Console.warning("jobs", "grade %s in job_grades is left out, there is no job named %s", tostring(v.grade), v.job_name)
        end
    end

    for name, v in pairs(Jobs) do
        if next(v.grades) == nil then
            Jobs[name] = nil
            Console.warning("jobs", "job %s is left out, it has no grade in job_grades", name)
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
