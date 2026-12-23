Config = {}

--@ The squads are in config/squads, how a blip looks at first is in config.blips.lua

--@ How often the server looks where the members of a squad are, in ms. A squad can have its own update.
--@ Nothing is read or sent for a squad nobody looks at
Config.Update = 1000

--@ A member is sent again after moving this many meters or turning this many degrees
Config.MinMove = 2.0
Config.MinTurn = 12

--@ Only members in the same dimension (routing bucket) see each other
Config.SameDimension = true

--@ The client moves a blip smoothly to its next place, one step every so many ms. false lets it jump
Config.Smooth = 50

--@ A blip that has to go further than this many meters at once jumps there, after a teleport for example
Config.JumpDistance = 250.0

--@ Shows the own blip too. Helps to try a look alone
Config.ShowSelf = false

--@ Which name shows: "character" (the name in the game) or "account" (the name of the Steam or FiveM account).
--@ With "character" a name a script gave a player in raven_playersname goes before it
Config.Name = "character"

--@ Seconds between two looks at the names, for players who got another one. false reads a name only once
Config.NameSeconds = 60
