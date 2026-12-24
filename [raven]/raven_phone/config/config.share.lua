--@ Handing something to somebody next to the player: a contact or the number of an account. Its switches are in config.features.lua
Config.Share = {
    --@ How far away somebody can be, in metres, and how many the phone lists
    range = 6.0,
    most = 8,
    --@ false: strangers are listed without their name and picture, for servers where a mask should hide who somebody is
    names = true,
    --@ Seconds the other one has to say yes
    wait = 45,
    --@ How many one player can offer within a minute
    offers = 10,
    --@ How close a phone has to be to scan a code, in metres. A code is gone when its page is closed, or after so many minutes
    scan = 3.0,
    minutes = 10,
}

--@ Asking for money in a chat, and splitting a bill in a group
Config.Bills = {
    --@ How many one player can send within an hour
    hour = 20,
    --@ Letters of what it is for
    note = 60,
    --@ Days until one is deleted, 0 = never. Its message goes with Config.Messages.keep
    keep = 60,
}

--@ Envelopes with money in a chat. How much, how many and how long is up to the bank, how many in an hour is Config.Bills.hour
Config.Envelopes = {
    --@ Letters of the wish on it
    wish = 60,
    --@ What they look like, the first one is chosen at the beginning: "wave", "sun", "leaf" and "night"
    designs = { "wave", "sun", "leaf", "night" },
}
