Config.Hooks = Config.Hooks or {}

--@ note = { name, game, label, hint, icon, color, keys, rounds, misses, time, position, ... }, the game after the config and the
--@ options of the script were put together. stats = { reason, perfect, misses, time }, see the README

--@ Runs before a game shows. Return false to refuse it, handcuffed for example. The script then gets nil
---@param note table the game: name, game, label, position, cancel and the values of its preset
---@return boolean|nil false refuses it, the script gets nil
Config.Hooks.WillStart = function(note)
    return true
end

--@ The game is over
---@param note table the game that was played
---@param won boolean
---@param stats table { reason, perfect, misses, time }
Config.Hooks.OnOver = function(note, won, stats)
end

--@ Runs before every sound, only while Config.Sounds is on. name is start, step, hit, perfect, miss, won or lost.
--@ Return true when you played one yourself
---@param name string "start", "step", "hit", "perfect", "miss", "won" or "lost"
---@param note table the game that is played
---@return boolean|nil true when you played one yourself
Config.Hooks.PlaySound = function(name, note)
    return false
end
