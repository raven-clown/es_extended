--@ Every part on its own: true, false, or a table with its options. What is off is gone from the screen, no loop runs for it, and the
--@ server refuses it

--@ Rooms
--@ gangs       a gang against another gang. Needs raven_gangsystem
--@ citizens    a gang against people without one. Needs raven_gangsystem
--@ open        anybody picks a side
--@ password    open rooms can have a password
--@ call        members of both sides are asked to join with one key when a room is made
--@             citizens   people without a gang are asked as well
--@ schedule    matches for later, see config.schedule.lua
--@ challenge   leaders challenge another gang without the council, see config.challenge.lua. Off until you want it
--@ rates       how often somebody won, next to their name in the room, and the last meetings of both sides
--@ council     pausing and cancelling a match
--@ spectate    watching a match from outside, later than it happens, see config.spectate.lua
--@ custody     whoever is in handcuffs or in jail stays out of a match. Needs raven_police
--@
--@ Match
--@ locker      a locker in the middle of each base while nobody fights. Needs raven_vault
--@ lock        how many of each weapon one side can hold at once
--@             sets       limits can be saved and used again
--@ revive      members of a side get each other up during a round
--@ friendly    a room can turn on that members of a side hurt each other
--@ surrender   more than half of a side gives a round up. Needs raven_ambulance
--@ ring        whoever leaves the arena loses health after a while
--@ shrink      the arena gets smaller near the end of a round
--@ kits        a room hands out the same weapons to everybody, see config.kits.lua
--@ back        whoever lost the connection comes back into their side
--@ substitutes free places are filled during a break
--@ ready       both sides skip a break when everybody is ready
--@
--@ When something goes wrong
--@ watch       council mode: the council flies through a match unseen
--@ correct     the council puts a running match right: health, places, weapons, people, time, score, the round again
--@ chat        a chat of the own side
--@ reports     players write to the council from the match. Needs watch
--@ unstuck     whoever is stuck goes back to the base once in a match. The button is in the chat, so chat or reports has to be on
--@ agree       the heads of both sides agree on a pause or on playing the round again. In the same place
--@
--@ Screen while a match runs
--@ bar         the score bar
--@             faces      pictures of the characters
--@ table       the table while its key is held
--@ feed        who killed whom
--@ buffs       buffs of the own side, and the own ones with their time
--@ round, result, winner, victory, summary
--@             the big screens. Each one is left out on its own
--@ sounds      sounds of the game with the big screens
--@ slow        the game runs a little slower for a moment when a round ends
--@
--@ After a match
--@ points      rank points of raven_gangsystem
--@ story       points of a story the two gangs have in raven_gangsystem
--@ mvp         the best player of a match
--@ prizes      money or items for the winners and the best player, see config.prizes.lua. Off until you want it
--@ awards      small awards in the summary
--@ play        the best moment of a match, played again before the summary
--@ announce    one line about the result for people who were not in it
--@
--@ What stays
--@ history     every match that was played, with its rounds and people
--@             results is on its own: the council puts the result of a match right. Needs history
--@ ranking     rankings in the window
--@             gangs, players, weapons     each one on its own
--@ stats       a page with the numbers of one person
--@ extra       other scripts add points and numbers of their own

Config.Features = {
    gangs = true,
    citizens = true,
    open = true,
    password = true,
    call = { citizens = true },
    schedule = true,
    challenge = false,
    rates = true,
    council = true,
    spectate = true,
    custody = true,

    locker = true,
    lock = { sets = true },
    revive = true,
    friendly = true,
    surrender = true,
    ring = true,
    shrink = false,
    kits = true,
    back = true,
    substitutes = true,
    ready = true,

    watch = true,
    correct = true,
    chat = true,
    reports = true,
    unstuck = true,
    agree = true,

    bar = { faces = true },
    table = true,
    feed = true,
    buffs = true,
    round = true,
    result = true,
    winner = true,
    victory = true,
    summary = true,
    sounds = true,
    slow = true,

    points = true,
    story = true,
    mvp = true,
    prizes = false,
    awards = true,
    play = true,
    announce = true,

    history = true,
    results = true,
    ranking = { gangs = true, players = true, weapons = true },
    stats = true,
    extra = true,
}
