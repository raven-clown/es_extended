--@ Event names of your framework
Config.EventRoute = {
    notify = "esx:showNotification",
}

--@ What raven_voice tells other scripts, next to every event and state of pma-voice, which go on as they are.
--@ On the server:
--@   raven_voice:radio  (playerId, channel, before)   0 is no channel
--@   raven_voice:call   (playerId, channel, before)
--@   raven_voice:staffMute (playerId, muted, seconds, by)
--@ On the client:
--@   raven_voice:muted  (muted)                        the own microphone
--@   raven_voice:radio  (channel)
--@   raven_voice:call   (channel)
