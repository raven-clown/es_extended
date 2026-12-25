BillChannels = {}

--@ What each channel of config.channels.lua may do. Never more than Config.Features allows, whatever is written there

local Channels = BillChannels

local PARTS <const> = { bills = true, history = true, sources = true, pay = true, answer = true, dispute = true, plan = true }
local PAY <const> = { part = true, all = true, choose = true, others = true }

local function payOf(raw, features, say)
    if not raw or not features.pay then
        return false
    end
    local given, out = type(raw) == "table" and raw or {}, {}
    for name, value in pairs(given) do
        if not PAY[name] or type(value) ~= "boolean" then
            say("pay has part, all, choose and others, each one true or false, not %s", tostring(name))
        end
    end
    for name in pairs(PAY) do
        out[name] = features.pay[name] == true and (given[name] == nil or given[name] == true)
    end
    return out
end

---@param raw table|nil Config.Channels
---@param features table of BillFeatures.read
---@param say fun(what: string, text: string)
---@return table<string, table> { [name] = { bills, history, sources, answer, dispute, plan = booleans, pay = false or { part, all, choose, others } } }
function Channels.read(raw, features, say)
    local out = {}
    if not features.channels then
        return out
    end
    if raw ~= nil and type(raw) ~= "table" then
        say("Config.Channels", "has to be a table")
        raw = nil
    end
    for name, entry in pairs(raw or {}) do
        local function wrong(text, ...)
            say("Config.Channels." .. tostring(name), select("#", ...) > 0 and text:format(...) or text)
        end
        if type(name) ~= "string" or entry ~= false and type(entry) ~= "table" then
            wrong("has to be a table with a name, or false")
        elseif entry then
            for part, value in pairs(entry) do
                if not PARTS[part] then
                    wrong("does not know %s", tostring(part))
                elseif type(value) ~= "boolean" and not (part == "pay" and type(value) == "table") then
                    wrong("%s has to be true or false, it is turned off", part)
                end
            end
            out[name] = {
                bills = entry.bills == true, sources = entry.sources == true, answer = entry.answer == true,
                history = entry.history == true and features.history ~= false, dispute = entry.dispute == true and features.dispute ~= false,
                plan = entry.plan == true and features.plan ~= false and features.pay ~= false,
                pay = payOf((entry.pay == true or type(entry.pay) == "table") and entry.pay, features, wrong),
            }
        end
    end
    return out
end

return Channels
