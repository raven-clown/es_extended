Config.Calls = {
    enable = true,
    --@ Seconds it rings
    ring = 30,
    --@ People in one call
    people = 6,
    --@ Lets players hide their number
    hide = true,
    --@ On speaker everybody within range metres hears the others of the call. volume goes from 0 to 1, most is the number of listeners
    speaker = { enable = true, range = 8.0, volume = 0.6, most = 16 },
    --@ Somebody who did not answer so many times in a row can not be called for so many seconds
    pause = { tries = 5, seconds = 120 },
    --@ Rows the list of calls shows, and days until one is deleted, 0 = never
    history = 100,
    keep = 30,
}

--@ The list of services says whether anybody is on duty there, never how many. false: it says nothing
Config.ServiceStatus = true

--@ The services of the city. A call rings at everybody with the job who has a phone and no call, the first one who answers has it.
--@ A message is one request everybody with the job sees, and one of them takes it. One line is all another job needs for that.
--@   name     its name is in config.locale.lua as service_<name>
--@   jobs     { police = 0 }: from that grade up. A service is only in the phone when the server has one of its jobs
--@   duty     true: only who is on duty
--@   call     false: nobody can call it
--@   write    false: nobody can write to it
Config.Services = {
    { name = "police", number = "191", jobs = { police = 0 }, duty = true },
    { name = "ambulance", number = "1669", jobs = { ambulance = 0 }, duty = true },
    { name = "mechanic", number = "1137", jobs = { mechanic = 0 }, duty = true },
    { name = "council", number = "1111", jobs = { council = 0 }, duty = true },
}
