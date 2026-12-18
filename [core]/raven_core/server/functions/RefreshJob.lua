---@param jobName string
---@return boolean refreshed false when the job has no row or no grades
return function(jobName)
    if type(jobName) ~= "string" then
        return false
    end

    local job = MySQL.single.await("SELECT * FROM jobs WHERE name = ?", { jobName })
    local grades = job and MySQL.query.await("SELECT * FROM job_grades WHERE job_name = ?", { jobName })

    if not job or not grades or #grades == 0 then
        return false
    end

    job.grades = {}

    for i = 1, #grades do
        job.grades[tostring(grades[i].grade)] = grades[i]
    end

    ESX.Jobs[jobName] = job

    local players = Core.playersByJob[jobName]

    if players then
        local current = {}

        for _, xPlayer in pairs(players) do
            current[#current + 1] = xPlayer
        end

        for i = 1, #current do
            local xPlayer = current[i]
            local grade = tostring(xPlayer.job.grade)

            if job.grades[grade] then
                xPlayer.setJob(jobName, grade)
            else
                xPlayer.setJob("unemployed", "0")
            end
        end
    end

    TriggerEvent("esx:jobRefreshed", jobName)

    return true
end
