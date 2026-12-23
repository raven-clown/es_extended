RadioTags = {}

--@ The tags of the jobs. Both sides read the same config, so a tag travels as its place in the sorted list, 0 for none

---@param tags table<string, table|string>
function RadioTags.new(tags)
    local jobs, numbers = {}, {}
    for job, tag in pairs(type(tags) == "table" and tags or {}) do
        if type(job) == "string" and (type(tag) == "string" or type(tag) == "table") then
            jobs[#jobs + 1] = job
        end
    end
    table.sort(jobs)
    for i = 1, #jobs do
        numbers[jobs[i]] = i
    end

    local self = {}

    ---@return integer
    function self.number(job)
        return numbers[job] or 0
    end

    ---@return table? tag { text, color }
    function self.read(number)
        local tag = tags[jobs[number]]
        if type(tag) == "string" then
            return { text = tag }
        end
        return tag and { text = tostring(tag.text or ""), color = tag.color } or nil
    end

    return self
end

return RadioTags
