Locale = Locale or {}

--@ Names of the keys in the game's key settings
Locale.KeyLabel = "Open the staff panel"
Locale.NoClipLabel = "Staff noclip"

--@ Notification a player gets when warned. %s is what the staff member wrote
Locale.Warned = "Staff warning: %s"

--@ Notification a player gets when staff give them items or money
Locale.Received = "Staff sent you something. Check your inventory."

--@ Stands in the police record or on the bill when staff let somebody out of jail or cancel a bill. Who it was is in the audit list
Locale.CityReason = "Staff decision"

--@ /report messages. %s is the report number, then the staff name, the answer or the seconds left
Locale.ReportSent = "Report #%s sent. Staff will look at it soon."
Locale.ReportShort = "Write what happened after /report, at least a few words."
Locale.ReportCooldown = "Wait %s seconds before sending another report."
Locale.ReportOpen = "You already have reports waiting. Staff will answer them first."
Locale.ReportFailed = "The report could not be sent. Try again in a moment."
Locale.ReportClaimed = "Report #%s is being handled by %s."
Locale.ReportAnswered = "Report #%s closed: %s"
Locale.ReportClosed = "Report #%s closed."
--@ Notification staff get for a new report: number, player name, server ID
Locale.ReportNew = "Report #%s from %s [%s]"

--@ Notice staff get for a new anticheat flag: player name, server ID, reason
Locale.FlagNew = "Flag: %s [%s] %s"

--@ Restart banner and kick text. %s is the minutes left
Locale.RestartWarn = "The server restarts in %s minutes. Finish what you are doing and get somewhere safe."
Locale.RestartNow = "The server is restarting now."
Locale.RestartCancelled = "The server restart was cancelled."
Locale.RestartKick = "The server is restarting. Come back in a minute."

--@ Panel text. Leave empty for English, or set any key listed in web/src/lib/i18n.js to replace it
--@ %s is filled in order, for example page = "Page %s of %s"
Locale.UI = {}
