--@ Appointments in the calendar, of one player or of a chat. Their time is the real one, everybody sees it in their own time zone
Config.Plans = {
    --@ Appointments one player keeps, and one chat together
    most = 200,
    room = 50,
    --@ Letters in the title and in the note
    title = 60,
    note = 2000,
    --@ Minutes before it the phone reminds, as the player picks them. -1 = not at all
    remind = { -1, 0, 5, 15, 30, 60, 1440 },
    --@ Days an appointment that is over is kept, 0 = always
    keep = 180,
}
