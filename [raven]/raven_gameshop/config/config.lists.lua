--@ Prizes with a name of their own. A set takes them all with list = "tools", or has them as one prize that is drawn again:
--@ { list = "tools", weight = 5 }. A list can hold other lists. The prizes are the same as in config/sets/boxes.lua
AddList({
    name = "tools",
    label = "A tool",
    prizes = {
        { item = "fixkit", weight = 70 },
        { item = "lockpick", count = 2, weight = 30 },
    },
})
