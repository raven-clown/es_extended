PoliceBook = {}

--@ Everything the config says, read once on each side

local Rights = PoliceRights

---@param config table Config
---@param say fun(what: string, text: string)|nil
---@return table { features, settings }
function PoliceBook.new(config, say)
    local function speaker(what)
        return function(text, ...)
            if say then
                say(what, text:format(...))
            end
        end
    end
    local features = PoliceFeatures.read(config.Features, speaker("Config.Features"))
    return { features = features, settings = PoliceSettings.read(config, speaker("the config:")) }
end

--@ What a player may do right now
---@param book table
---@param job table|nil { name, grade, onDuty }
---@return table<string, boolean>|nil rights nil when there are none
function PoliceBook.rights(book, job)
    if not job or book.settings.duty and job.onDuty == false then
        return nil
    end
    return Rights.of(book.settings.jobs, job.name, job.grade)
end

--@ One line of text without anything a screen could stumble over, cut to so many letters, never half of one
---@param most integer
---@return string
function PoliceBook.line(text, most)
    text = tostring(text or ""):gsub("%c", " ")
    if not utf8.len(text) then
        text = text:gsub("[\128-\255]", "")
    end
    text = text:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    local at = utf8.offset(text, most + 1)
    return at and text:sub(1, at - 1) or text
end

return PoliceBook
