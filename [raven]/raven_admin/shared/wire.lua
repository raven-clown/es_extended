AdminWire = {}
local Wire = AdminWire

--@ How the server and the client pass things to each other, so names and texts both sides know do not travel

--@ One row of the anticheat feed. handled is the staff member who marked it as done
Wire.flag = RavenRow.new({ "id", "license", "src", "name", "reason", "detail", "count", "first", "time", "online", "handled" })

--@ What happened to a player report
Wire.REPORT = { new = 1, claim = 2, close = 3 }
Wire.REPORT_NAMES = { "new", "claim", "close" }

--@ A warning text from before 1.7.0 has no place for the words of the staff member, they follow it
if Locale and type(Locale.Warned) == "string" and not Locale.Warned:find("%s", 1, true) then
    Locale.Warned = Locale.Warned:gsub("%%", "%%%%") .. "%s"
end

return Wire
