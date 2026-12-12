---@param name string
---@param label string
---@param grades { grade: number, name: string, label: string, salary: number, skin_male?: table, skin_female?: table }[]
---@return boolean created
return function(name, label, grades)
    if type(name) ~= "string" or name == "" or type(label) ~= "string" or type(grades) ~= "table" or #grades == 0 then
        ESX.Trace('error', "ESX.CreateJob needs a name, a label and at least one grade", true)
        return false
    end

    local queries = {
        { query = "INSERT INTO jobs (name, label) VALUES (?, ?) ON DUPLICATE KEY UPDATE label = VALUES(label)", values = { name, label } },
        { query = "DELETE FROM job_grades WHERE job_name = ?", values = { name } },
    }

    for i = 1, #grades do
        local grade = grades[i]

        if type(grade.grade) ~= "number" or type(grade.name) ~= "string" then
            ESX.Trace('error', ("ESX.CreateJob grade #%d of ^5%s^7 is invalid"):format(i, name), true)
            return false
        end

        queries[#queries + 1] = {
            query = "INSERT INTO job_grades (job_name, grade, name, label, salary, skin_male, skin_female) VALUES (?, ?, ?, ?, ?, ?, ?)",
            values = { name, grade.grade, grade.name, grade.label or grade.name, Core.ToCount(grade.salary, true) or 0, json.encode(grade.skin_male or {}), json.encode(grade.skin_female or {}) },
        }
    end

    if not ESX.Transaction(queries) then
        return false
    end

    return ESX.RefreshJob(name)
end
