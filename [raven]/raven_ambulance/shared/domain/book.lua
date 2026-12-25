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
    return {
        features = MedicFeatures.read(config.Features, speaker("Config.Features")),
        settings = MedicSettings.read(config, MedicMode.place, speaker("the config:")),
    }
end

return MedicBook
