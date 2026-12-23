Config.Messages = {
    --@ Letters in one message
    length = 500,
    --@ How many come at once when somebody scrolls up
    page = 30,
    --@ Seconds a message can be taken back, 0 = never
    unsend = 600,
    --@ People in one group, letters in its name, new groups of one player in a day
    people = 30,
    groupName = 30,
    groups = 5,
    --@ Letters in a nickname. It counts in one chat only, and everybody in that chat sees it
    nick = 20,
    --@ Colours of a chat: the own messages from top to bottom. The names are in config.locale.lua as theme_<name>
    themes = {
        { name = "sea", colors = { "#19b5b0", "#0a7f8c" } },
        { name = "leaf", colors = { "#3fb56f", "#1c8450" } },
        { name = "gold", colors = { "#d9992b", "#a86a0c" } },
        { name = "sunset", colors = { "#f5814e", "#cf4a35" } },
        { name = "rose", colors = { "#ea5f8f", "#bf2f66" } },
        { name = "grape", colors = { "#9a74f2", "#6a3fd0" } },
        { name = "night", colors = { "#66738c", "#3d485e" } },
    },
    --@ For how many minutes a chat can be made quiet. "Until I turn it off" is always there
    mute = { 60, 480, 10080 },
    --@ Messages one chat can pin
    pins = 10,
    --@ New people one player can write to within an hour. Somebody they talked to before does not count
    strangers = 10,
    --@ The same for people put into a group
    invites = 30,
    --@ The same text again within so many seconds
    same = { times = 3, within = 20 },
    --@ Days until a message is deleted, 0 = never
    keep = 60,
    --@ ms between two writes to the database, and how many messages may wait while it does not answer
    write = 1000,
    waiting = 5000,
}

--@ When old messages and calls are deleted, by the clock of the server
Config.CleanAt = "05:30"
