Config.Hooks = Config.Hooks or {}

--@ note = { name, game, label, hint, icon, color, keys, rounds, misses, time, position, ... }, the game after the config and the
--@ options of the script were put together. stats = { reason, perfect, misses, time }, see the README

--@ Runs before a game shows. Return false to refuse it, handcuffed for example. The script then gets nil
Config.Hooks.WillStart = function(note)
    return true
end

--@ The game is over
Config.Hooks.OnOver = function(note, won, stats)
end

--@ Runs before every sound, only while Config.Sounds is on. name is start, step, hit, perfect, miss, won or lost.
--@ Return true when you played one yourself
Config.Hooks.PlaySound = function(name, note)
    return false
end
