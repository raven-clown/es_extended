CouncilBook = {}

--@ Everything the config says, read once on each side

---@param config table Config
---@param say fun(what: string, text: string)|nil
---@return table { features, settings }
function CouncilBook.new(config, say)
    local function speaker(what)
        return function(text, ...)
            if say then
                say(what, text:format(...))
            end
        end
    end
    local features = CouncilFeatures.read(config.Features, speaker("Config.Features"))
    return { features = features, settings = CouncilSettings.read(config, speaker("the config:"), features.police ~= false) }
end

--@ One line of text without anything a screen could stumble over, cut to so many letters, never half of one
---@param most integer
---@return string
function CouncilBook.line(text, most)
    text = tostring(text or ""):gsub("%c", " ")
    if not utf8.len(text) then
        text = text:gsub("[\128-\255]", "")
    end
    text = text:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    local at = utf8.offset(text, most + 1)
    return at and text:sub(1, at - 1) or text
end

return CouncilBook
