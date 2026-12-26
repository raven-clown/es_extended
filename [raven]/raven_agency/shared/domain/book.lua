AgencyBook = {}

--@ Everything the config says, read once on each side

---@param config table Config
---@param say fun(what: string, text: string)|nil
---@return table { features, settings }
function AgencyBook.new(config, say)
    local function speaker(what)
        return function(text, ...)
            if say then
                say(what, text:format(...))
            end
        end
    end
    local features, settings = AgencyFeatures.read(config.Features, speaker("Config.Features")), AgencySettings.read(config, speaker("the config:"))
    for _, name in ipairs(settings.order) do
        local agency = settings.agencies[name]
        if features.duty and not agency.anywhere and #agency.points == 0 then
            speaker("the config:")("nobody can come on duty in %s, it has no points and anywhere is not true", name)
        end
        if features.pay and agency.pay and not agency.pay.every and not features.pay.now then
            speaker("the config:")("nobody is ever paid in %s, every and Features.pay.now are both false", name)
        end
    end
    return { features = features, settings = settings }
end

--@ One line of text without anything a screen could stumble over, cut to so many letters, never half of one
---@param most integer
---@return string
function AgencyBook.line(text, most)
    text = tostring(text or ""):gsub("%c", " ")
    if not utf8.len(text) then
        text = text:gsub("[\128-\255]", "")
    end
    text = text:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
    local at = utf8.offset(text, most + 1)
    return at and text:sub(1, at - 1) or text
end

--@ 12,500
---@param value integer
---@return string
function AgencyBook.number(value)
    local text = tostring(math.abs(value)):reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return (value < 0 and "-" or "") .. text
end

return AgencyBook
