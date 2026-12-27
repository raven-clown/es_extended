Config.Hooks = Config.Hooks or {}

--@ A blip was made or got another look. member = { id, name, squad, kind, dead }. The place to change it further
---@param blip integer the handle of the blip
---@param member table { id, name, squad, kind, dead }
Config.Hooks.OnBlip = function(blip, member)
end
