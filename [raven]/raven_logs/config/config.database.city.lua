--@ Queries for the page of a player that read tables of the framework. Those of raven_logs itself are in config.database.lua

--@ The saved job of a character, for somebody who is away
---@return table|nil { job = "police", grade = 2 }
function Config.DatabaseCityJob(identifier)
    return MySQL.single.await("SELECT `job`, `job_grade` AS `grade` FROM `users` WHERE `identifier` = ?", { identifier })
end

--@ What jobs and their grades are called now
---@param names string[]
---@return { name: string, label: string }[] jobs, { job: string, grade: integer, label: string }[] grades
function Config.DatabaseCityJobNames(names)
    return MySQL.query.await("SELECT `name`, `label` FROM `jobs` WHERE `name` IN (?)", { names }) or {},
        MySQL.query.await("SELECT `job_name` AS `job`, `grade`, `label` FROM `job_grades` WHERE `job_name` IN (?)", { names }) or {}
end
