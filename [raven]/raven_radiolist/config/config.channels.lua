Config.Channels = {
    --@ The channels a player can type
    min = 1,
    max = 999,

    --@ Channels with a name or with rules. A player sees the ones they may use as buttons in the radio.
    --@ { 1, label = "Police" } is one channel, { 10, to = 19 } all from 10 to 19 (these have no button). The first one that fits counts
    --@ jobs     { "mechanic", police = 2 }, police from grade 2 up
    --@ groups   { "admin" }. Jobs or groups, one of them is enough. Without both the channel is open to everyone
    --@ duty     true lets a job in only on duty
    --@ private  true lets nobody in but players a script let in with allowChannel
    --@ names    false shows nobody the list of this channel
    list = {
        { 1, label = "Police", jobs = { "police" } },
        { 2, label = "Police 2", jobs = { "police" } },
        { 3, label = "Medics", jobs = { "ambulance" } },
        { 4, label = "Emergency", jobs = { "police", "ambulance" } },
        { 5, label = "Mechanics", jobs = { "mechanic" } },
        --@ One for every gang of raven_gangsystem
        { 900, to = 949, private = true },
        -- { 999, label = "Staff", groups = { "admin" }, names = false },
    },
}
