--@ Looking people up, and who is wanted. Nothing of it can be deleted in the game, and every change has the name of who did it

Config.Records = {
    found = 30,         --@ people a search shows, 5 to 60
    page = 40,          --@ charges loaded at once, 20 to 100
}

--@ A warrant says that somebody has to be arrested, a watch only that officers should look out
Config.Wanted = {
    reason = 3,         --@ letters a reason needs
    --@ How many days one can last, in the order of the window. 0 has no end
    days = { 1, 3, 7, 30, 0 },
    usual = 7,          --@ which of them is chosen at first
    jailed = true,      --@ going to jail ends the warrant
}
