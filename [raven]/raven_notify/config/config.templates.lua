--@ Texts the server sends often. Only the number of the text and the values for its %s travel, the client has the rest.
--@
--@   exports.raven_notify:template(playerId, "restart", 10)
--@
--@ text is needed. title, kind, icon, duration and position are the same as in push, all of them optional.
--@ Keep this file the same on the server and the client: restart raven_notify after a change
Config.Templates = {
    restart = { text = "The server restarts in %s minutes", title = "Restart", kind = "warning", icon = "clock", duration = 10000 },
}
