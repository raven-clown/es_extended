--@ The config as the server uses it. Mistakes in it are told here and nowhere else

HudSetup = {}

local Setup = HudSetup

local function say(name)
    return function(text, ...)
        Console.warning("config", ("%s %s"):format(name, text), ...)
    end
end

Setup.features = HudFeatures.read(Config.Features, say("Config.Features"))
Setup.set = HudSettings.read(Config, say("Config"))
