--@ Settings of this resource itself. They are kept apart so the old config folder can be copied over as it is
Compat = {
    --@ Names a player's game may log, such as { ["garageSpawn"] = true }. Everything else from a game is ignored
    ClientLogs = {},
    --@ Logs one player's game may send each minute
    ClientPerMinute = 20,
    --@ Logs kept in memory while raven_logs is not running
    Hold = 500,
}
