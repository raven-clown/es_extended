MedicBook = {}

--@ Everything the config says, read once on each side

---@param config table Config
---@param say fun(what: string, text: string)|nil
---@return table { features, settings }
function MedicBook.new(config, say)
    local function speaker(what)
        return function(text, ...)
            if say then
                say(what, text:format(...))
            end
        end
    end
    local features = MedicFeatures.read(config.Features, speaker("Config.Features"))
    if features.calm and not features.dispatch then
        speaker("Config.Features")("calm does nothing without dispatch")
    end
    return { features = features, settings = MedicSettings.read(config, MedicMode.place, speaker("the config:")) }
end

--@ The first letters of a text, never half of one
---@param most integer
---@return string
function MedicBook.cut(text, most)
    local at = utf8.len(text) and utf8.offset(text, most + 1)
    if at then
        return text:sub(1, at - 1)
    end
    return utf8.len(text) and text or text:sub(1, most):gsub("[\128-\255]", "") .. ""
end

return MedicBook
