--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen, and the server refuses it

--@ today       rewards for the time online today. The clock itself stays, hours in the calendar need it
--@ calendar    rewards for days and hours in a round
--@             premium    the second track, for whoever has premium
--@ streak      a bonus for days in a row
--@ idle        standing still does not count. Off, so all the time online counts
--@             minutes    how long somebody may stand still, these minutes still count
--@             meters     how far they have to walk to count again
Config.Features = {
    today = true,
    calendar = { premium = true },
    streak = true,
    idle = false,
    -- idle = { minutes = 10, meters = 2 },
}
