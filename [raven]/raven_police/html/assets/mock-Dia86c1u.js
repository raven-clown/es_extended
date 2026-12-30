import{d as K,u as V}from"./index-CD19jxGh.js";const O=`--@ The board of cases: what was reported, who goes there and how it ended

Config.Board = {
    --@ Opens the window. Players can change the key in the settings of the game
    command = "cases",
    key = "F5",

    open = 5,           --@ minutes until a case that nobody takes is gone
    taken = 30,         --@ minutes until a case is closed by itself after somebody took it
    officers = 6,       --@ officers for one case at most
    most = 60,          --@ open cases at once, more are not accepted

    --@ The same kind again this close and this soon is the same case, Features.board.merge
    merge = { meters = 60, seconds = 60 },

    --@ Meters to the place at which an officer has arrived. Only whoever was there gets the case counted for the pay of raven_agency
    arrive = 80,
    --@ The same person reports again and the same officer closes it: it does not count again for so many minutes
    again = 10,
    --@ What can be chosen when a case is closed, and whether it counts. Leave one out and it can not be chosen
    results = {
        caught = true,      --@ caught
        fined = true,       --@ fined and let go
        nobody = true,      --@ nobody found
        ["false"] = false,  --@ false report
    },

    every = 2,          --@ seconds between two updates of the officers on the map, only for those who have it open
    latest = 5,         --@ closed cases below the open ones, 0 to 10

    --@ A picture for the map instead of the drawn one: an address the page can load, and the coordinates of its edges
    --@ picture = { url = "https://example.com/map.webp", west = -5660, east = 6700, north = 8400, south = -4060 },
    picture = false,
}

--@ The small cards for new cases, Features.board.cards. Every player can turn off kinds for themselves in the window
Config.Alerts = {
    seconds = 20,       --@ how long a card stays
    most = 4,           --@ cards at once, the oldest goes first
    --@ Held together with the number on the card to take the case. Players can change this key in the settings of the game
    hold = "LMENU",
    side = "right",     --@ "left" or "right"
    top = 8,            --@ percent of the screen above them
    sound = true,       --@ see NewCase in config.functions.client.lua
}

--@ What can be reported. id is the name for addCase and is saved with the case, so only change it when nothing old should be found under it.
--@   label    what everybody reads. A script can give a case a title of its own
--@   blur     meters the pin can be away from the real place
--@   again    seconds until the same person can report this kind again
--@   service  calls of raven_phone to this service become a case of this kind
Config.Kinds = {
    { id = "call", label = "Emergency call", blur = 0, again = 60, service = "police" },
    { id = "rob", label = "Robbery", blur = 25 },
    --@ raven_stealjobs moves the place by itself, see alert.blur there
    { id = "steal", label = "Theft", blur = 0 },
    { id = "other", label = "Report", blur = 0 },
}

Config.History = {
    days = 90,          --@ days a case is kept. 0 keeps all of them
    page = 40,          --@ cases loaded at once, 20 to 100
}
`,A=`--@ What somebody can be charged with, what it costs and how long they go to jail for it

Config.Charge = {
    distance = 5.0,     --@ meters to a suspect
    most = 5,           --@ people who can be charged at once, with the same charges
    cuffed = false,     --@ true: only somebody in handcuffs

    fine = 1000000,     --@ the most one person can be fined at once
    --@ A grade with the right "change" can set the fine and the time, from so many percent of the sum up to so many
    change = { least = 50, most = 150 },
    --@ Seconds in which the same person can not get the same charge again, so two officers do not write it down twice
    again = 60,

    --@ raven_billing: which agency of Config.Agencies there the fine is for, and minutes until it is taken by itself, false is what
    --@ raven_billing says
    agency = "police",
    minutes = false,
    --@ Without raven_billing as much of the fine is taken as they have in this account of the framework
    cash = "money",
    --@ The account of raven_banking that cash goes into, false takes it out of the game
    account = "job:police",
}

--@ The groups in the window, in this order
Config.ChargeGroups = {
    { id = "property", label = "Property" },
    { id = "person", label = "Persons" },
    { id = "officer", label = "Officers" },
    { id = "other", label = "Other" },
}

--@   code      is saved with every record, so never give it to another charge. 40 letters without a comma
--@   fine      0 costs nothing
--@   minutes   in jail, 0 is only a fine
Config.Charges = {
    { code = "robbery", group = "property", label = "Robbery", fine = 50000, minutes = 30 },
    { code = "bank_robbery", group = "property", label = "Bank robbery", fine = 120000, minutes = 60 },
    { code = "burglary", group = "property", label = "Burglary", fine = 25000, minutes = 20 },
    { code = "theft", group = "property", label = "Theft", fine = 10000, minutes = 15 },
    { code = "car_theft", group = "property", label = "Vehicle theft", fine = 20000, minutes = 20 },
    { code = "damage", group = "property", label = "Damaging property", fine = 5000, minutes = 5 },
    { code = "stolen_goods", group = "property", label = "Handling stolen goods", fine = 8000, minutes = 10 },
    { code = "fraud", group = "property", label = "Fraud", fine = 15000, minutes = 15 },

    { code = "assault", group = "person", label = "Assault", fine = 15000, minutes = 15 },
    { code = "armed_assault", group = "person", label = "Armed assault", fine = 30000, minutes = 25 },
    { code = "attempted_murder", group = "person", label = "Attempted murder", fine = 60000, minutes = 45 },
    { code = "murder", group = "person", label = "Murder", fine = 100000, minutes = 60 },
    { code = "kidnapping", group = "person", label = "Kidnapping", fine = 50000, minutes = 40 },
    { code = "threat", group = "person", label = "Threatening somebody", fine = 5000, minutes = 5 },
    { code = "extortion", group = "person", label = "Extortion", fine = 25000, minutes = 20 },

    { code = "flee", group = "officer", label = "Fleeing from the police", fine = 2000, minutes = 10 },
    { code = "resisting", group = "officer", label = "Resisting arrest", fine = 8000, minutes = 10 },
    { code = "obstruction", group = "officer", label = "Obstructing an officer", fine = 20000, minutes = 20 },
    { code = "officer_assault", group = "officer", label = "Assaulting an officer", fine = 50000, minutes = 30 },
    { code = "false_report", group = "officer", label = "False report", fine = 3000, minutes = 5 },
    { code = "bribery", group = "officer", label = "Bribery", fine = 20000, minutes = 15 },
    { code = "impersonation", group = "officer", label = "Posing as an officer", fine = 15000, minutes = 15 },

    { code = "black_money", group = "other", label = "Carrying dirty money", fine = 2000, minutes = 10 },
    { code = "mask", group = "other", label = "Hiding the face with a mask", fine = 5000, minutes = 10 },
    { code = "weapon", group = "other", label = "Weapon in a restricted area", fine = 8000, minutes = 10 },
    { code = "illegal_weapon", group = "other", label = "Illegal weapon", fine = 30000, minutes = 20 },
    { code = "drugs", group = "other", label = "Possession of drugs", fine = 10000, minutes = 15 },
    { code = "dealing", group = "other", label = "Dealing in drugs", fine = 40000, minutes = 30 },
    { code = "trespassing", group = "other", label = "Trespassing", fine = 3000, minutes = 5 },
    { code = "reckless", group = "other", label = "Reckless driving", fine = 5000, minutes = 0 },
    { code = "speeding", group = "other", label = "Speeding", fine = 2000, minutes = 0 },
    { code = "no_license", group = "other", label = "Driving without a license", fine = 3000, minutes = 0 },
}
`,P=`--@ Where prisoners are kept, and how their time is counted. The server counts it

Config.Jail = {
    least = 5,          --@ minutes, a shorter time is raised to this
    most = 120,         --@ minutes, also when somebody inside is charged again
    --@ While they are not in the game: "stop" and the time waits for them, "run" and it goes on
    offline = "stop",
    save = 60,          --@ seconds between two times it is written down, a server that crashes loses no more than this

    --@ The routing bucket prisoners are kept in. Whoever is let out comes back to 0, the one of everybody
    bucket = 0,

    --@ Seconds after which somebody who dies in jail gets up again inside, needs raven_ambulance. false leaves it to the medics
    revive = 15,
    --@ Letters a reason for letting somebody out or for a shorter time needs
    reason = 3,

    --@ What they wear over their own clothes, which are never changed. Keys of the skin of the core, false changes nothing
    clothes = {
        male = { mask_1 = 0, tshirt_1 = 15, tshirt_2 = 0, torso_1 = 146, torso_2 = 0, arms = 119, pants_1 = 3, pants_2 = 7, shoes_1 = 12, shoes_2 = 12, chain_1 = 0, bproof_1 = 0, helmet_1 = -1, bags_1 = 0 },
        female = { mask_1 = 0, tshirt_1 = 3, tshirt_2 = 0, torso_1 = 38, torso_2 = 3, arms = 2, pants_1 = 3, pants_2 = 15, shoes_1 = 66, shoes_2 = 5, chain_1 = 0, bproof_1 = 0, helmet_1 = -1, bags_1 = 0 },
    },
}

--@ The name is saved with every record, so do not give it to another place.
--@   order     its place in the window, the first one that fits is chosen
--@   inside    where they come to, with the heading
--@   out       where they are let go
--@   radius    meters around inside, or around center, that they can not leave
--@   most      minutes, whoever gets more goes to another place
--@   enable    false: nobody new comes here
Config.Prisons = {
    prison = {
        label = "Prison",
        order = 1,
        inside = vector4(1691.6, 2565.6, 45.56, 180.0),
        out = vector4(1848.6, 2585.8, 45.67, 270.0),
        center = vector3(1680.0, 2600.0, 45.56),
        radius = 165.0,
    },
    station = {
        label = "Cells of the station",
        order = 2,
        inside = vector4(459.6, -994.3, 24.91, 270.0),
        out = vector4(427.5, -981.0, 30.71, 90.0),
        radius = 25.0,
        most = 20,
    },
}
`,W=`--@ Every text of raven_police. The same file on server and client, and in the page

Config.Locale = {
    --@ Why something did not work
    not_now = "That is not possible right now",
    no_right = "Your rank can not do that",
    no_data = "That could not be loaded, try again in a moment",
    nobody = "There is nobody close enough",
    nobody_cuffed = "There is nobody in handcuffs close enough",
    no_vehicle = "There is no vehicle close enough",
    no_menu = "There is no menu on this server",
    you_dead = "You are down",
    you_in_cuffs = "You are in handcuffs",
    in_vehicle = "Get out of the vehicle first",
    too_far = "They are too far away",
    target_vehicle = "They are in a vehicle",
    target_dead = "They are down, call a medic",
    target_moved = "They got away",
    you_in_event = "Not while you are in a match or an event",
    target_in_event = "They are in a match or an event",
    cancelled = "Cancelled",
    busy = "Somebody is busy with that already",

    --@ Handcuffs
    not_helpless = "They have to put their hands up, lie on the ground or be stunned",
    has_cuffs = "They are in handcuffs already",
    no_cuffs = "They are not in handcuffs",
    cuffed = "%s is in handcuffs",
    uncuffed = "%s is free",
    you_cuffed = "You are in handcuffs",
    you_uncuffed = "Your handcuffs are off",
    cuffs_rest = "Your handcuffs are off until this is over",

    --@ Escorting. The first ones are the answers of raven_hold
    taken = "Somebody is walking them already",
    target_busy = "They are carrying somebody",
    zone = "Nobody can be walked along here",
    forbidden = "Nobody can be walked along right now",

    --@ Vehicles
    car_far = "The vehicle is too far away",
    car_moves = "The vehicle has to stand still",
    car_locked = "The vehicle is locked",
    car_driver = "Somebody sits at the wheel",
    car_taken = "Somebody sits in it",
    car_full = "There is no free seat",
    owner = "%s belongs to %s",
    owner_group = "%s belongs to %s, vehicle of %s",
    owner_nobody = "%s is not registered to anybody",
    impounded = "The vehicle was impounded",
    work_impound = "Impounding",
    work_cuff = "Putting on handcuffs",
    work_uncuff = "Taking off handcuffs",

    --@ Cases
    case_gone = "This case is closed already",
    case_full = "Enough officers are on this case",
    have_case = "Close or leave your own case first",
    on_it = "You are on this case already",
    not_owner = "Only whoever took it first closes this case",
    case_yours = "You are on your way: %s",
    case_late = "Your case was closed, its time ran out",

    --@ Charges and fines
    charged = "%d charged",
    charged_already = "They were charged with that a moment ago",
    no_charges = "Choose what they are charged with",
    too_many = "That is too many people at once",
    bad_numbers = "The fine or the time is out of range",
    no_minutes = "Nothing of that leads to jail",
    no_place = "No place takes somebody for that long",
    you_fined = "You were fined $%s",
    fine_cash = "$%s of your cash paid the fine",
    --@ On the bill and at the bank, when a charge has no name any more
    fine = "Fine",

    --@ Jail
    you_in_jail = "You are in jail",
    you_jailed = "You go to jail for %d minutes",
    jail_over = "Your time is over, you are free",
    jail_less = "Your time is %d minutes shorter",
    jail_city = "%s went to jail for %d minutes",
    not_jailed = "They are not in jail any more",
    not_yourself = "Somebody else has to do that for you",
    need_reason = "Write down a reason",
    freed = "%s is free",
    shortened = "%s has less time now",

    --@ Wanted
    owner_warrant = "There is a warrant for %s",
    owner_watch = "Officers look out for %s",
    not_wanted = "Nobody looks for them any more",

    --@ Curfew
    curfew_on = "Curfew over %d m, it ends in %d minutes",
    curfew_off = "The curfew is over",
    curfew_full = "There are too many curfews already",
    curfew_gone = "This curfew is over already",
    curfew_early = "Wait a moment before the next curfew",
    curfew_moved = "Stay where the curfew shall be",
    curfew_inside = "You are in a curfew, get out of here",
    curfew_over = "The curfew here is over",
    curfew_start = "New around you",
    curfew_size = "%d m",
    curfew_name = "Name, empty for the street",
    curfew_left = "%d min",
    curfew_end = "End it",
    curfew_open = "%d open",
    curfew_map = "Curfew: %s",

    --@ The countdown for a vehicle
    no_seat = "Sit in a vehicle for that",
    chase_early = "Wait a moment before the next countdown",

    --@ The menu
    menu_title = "Police",
    menu_card = "Identity card",
    menu_cuff = "Handcuffs",
    menu_escort = "Walk along",
    menu_vehicle = "Into or out of a vehicle",
    menu_search = "Search",
    menu_owner = "Owner of the vehicle",
    menu_impound = "Impound the vehicle",
    menu_curfew = "Curfew",
    menu_board = "Cases",
    --@ The same entry for a rank that does not see the cases
    menu_records = "Records and prisoners",
    menu_agency = "Agency",
    menu_waiting = "%d waiting",

    --@ In the key settings of the game
    key_menu = "Police: menu",
    key_cuff = "Police: handcuffs, in a vehicle the countdown to stop",
    key_board = "Police: cases",
    key_hold = "Police: hold to take a case",

    --@ The page
    ui = {
        title = "Police",
        close = "Close",
        now = "Now",
        history = "History",
        settings = "Alerts",
        settings_text = "A new case shows up at the edge of your screen. Turn off what you do not want to see.",
        back = "Back",

        none = "No open cases",
        none_text = "New ones show up here by themselves",
        waits = "waits {time}",
        reported = "Reported by",
        weapon = "Weapon seen",
        note = "Note",
        times = "Reported",
        times_value = "{n} times",
        closes = "Closes by itself in",
        take = "Take the case",
        join = "Join",
        leave = "Leave",
        finish = "Close the case",
        waypoint = "Waypoint",
        call_back = "Call back",
        latest = "Closed last",

        caught = "Caught",
        fined = "Fined and let go",
        nobody = "Nobody found",
        ["false"] = "False report",
        expired = "Nobody went",
        late = "Time ran out",
        script = "Closed",

        everybody = "Everybody",
        mine = "My cases",
        all_kinds = "Every kind",
        ever = "Any time",
        today = "Today",
        week = "This week",
        month = "This month",
        empty = "Nothing here",
        failed = "That could not be loaded",
        again = "Try again",
        --@ From January to December, with a space between two
        months = "Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec",

        legend_waits = "Waiting",
        legend_has = "Taken",
        legend_officer = "Officer",
        zoom_in = "Closer",
        zoom_out = "Further away",
        whole_map = "Whole map",
        you = "You",
        meters = "{n} m",
        kilometers = "{n} km",

        on_way = "{name} is on the way",

        --@ The pages in the header
        tab_cases = "Cases",
        tab_charge = "Charge",
        tab_prisoners = "Prisoners",
        tab_records = "Records",

        --@ Charging somebody
        suspects = "Suspects",
        within = "Within {n} m",
        cuffed = "In handcuffs",
        uncuffed = "No handcuffs",
        nobody_near = "Nobody is close enough",
        their_case = "The case it belongs to",
        no_case = "None",
        no_case_text = "Take a case to close it with this",
        search_charges = "Search charges",
        starred = "Stars",
        star = "Star",
        no_stars = "No stars yet",
        no_stars_text = "Press the star of a charge you need often",
        minutes = "{n} min",
        money = "\${n}",
        nothing_chosen = "Nobody chosen",
        people = "{n} people",
        before = "Charged {n} times",
        before_one = "Charged once",
        before_none = "Never charged",
        owes = "{n} not paid",
        owes_none = "nothing to pay",
        chosen_none = "Choose what it is about",
        chosen_none_text = "The sum shows up here",
        each = "for each of them",
        edit = "Change the numbers",
        edit_done = "Back to the usual sum",
        total_fine = "Fine",
        total_time = "Jail",
        range = "{least} to {most}",
        send_to = "Send to",
        do_jail = "Fine and send to jail",
        do_only_jail = "Send to jail",
        do_fine = "Only fine",

        --@ Prisoners
        everybody_in = "All {n}",
        search_name = "Search a name",
        col_name = "Name",
        col_charges = "Charges",
        col_place = "Place",
        col_left = "Time left",
        col_by = "Sent by",
        here = "In the game, {n}",
        away = "Away, the time stands still",
        away_runs = "Away, the time goes on",
        and_more = "and {n} more",
        no_charge = "No charge",
        out_of = "of {n}",
        how_many = "Minutes less",
        shorten = "Less time",
        free = "Let out",
        reason = "Reason",
        cancel = "Cancel",
        nobody_in = "Nobody is in jail",

        --@ Records
        search_people = "Name or id in the game",
        all_people = "All",
        warrants = "Warrants {n}",
        watches = "Watched {n}",
        warrant = "Warrant",
        watch = "Watched",
        endless = "Without an end",
        days_left = "{n} days left",
        day_left = "1 day left",
        hours_left = "{n} hours left",
        hour_left = "1 hour left",
        no_people = "Nobody found",
        more_people = "There are more, search for a name",
        no_person = "Choose somebody on the left",
        by_on = "{name}, {time}",
        give_warrant = "Issue a warrant",
        give_watch = "Look out for them",
        end_warrant = "End the warrant",
        end_watch = "Stop looking out",
        days = "{n} days",
        day = "1 day",
        sum_times = "Charged",
        sum_jailed = "In jail",
        sum_fines = "Fines",
        sum_owed = "Not paid",
        col_time = "Time",
        col_fine = "Fine",
        col_jail = "Jail",
        col_bill = "Bill",
        col_who = "By",
        paid = "Paid",
        owed = "Not paid",
        --@ A bill that is paid in parts, and without raven_billing: paid at once, or not because they had nothing
        part = "{n} left",
        cash = "Cash",
        broke = "Had no cash",
        cancelled = "Cancelled",
        was_shorter = "Less time: {text}",
        was_free = "Let out: {text}",
        no_records = "Never charged",
        now_inside = "In jail, {time} left",

        --@ The card of a prisoner
        in_jail = "In jail",

        --@ The cards that count down
        chase_title = "Stop the vehicle",
        chase_text = "The police tells you to stop",
        curfew_title = "Curfew",
        curfew_text = "Leave the area within",

        born = "Born",
        body = "Sex, height",
        m = "Male",
        f = "Female",
        cm = "{n} cm",
        job = "Job",
    },
}
`,D=n=>Object.fromEntries([...n.matchAll(/^\s*(?:\["(\w+)"\]|(\w+))\s*=\s*"((?:[^"\\]|\\.)*)",/gm)].map(([,e,h,_])=>[e??h,_])),L=D(W.slice(W.indexOf("ui = {"))),$=[...O.slice(O.indexOf("Config.Kinds")).matchAll(/^\s*\{ id = "\w+", label = "([^"]+)"/gm)].map(([,n])=>n),z=/[ก-๛]/.test(L.title),l=(n,e)=>z?e:n,f=l("Maximiliana Featherstonehaugh-Montgomery","เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล"),b=new URLSearchParams(location.search),o=n=>b.has(n),I=[...A.slice(A.indexOf("Config.ChargeGroups")).matchAll(/^\s*\{ id = "(\w+)", label = "([^"]+)"/gm)].map(([,n,e])=>({id:n,label:e})),G=[...A.matchAll(/^\s*\{ code = "\w+", group = "(\w+)", label = "([^"]+)", fine = (\d+), minutes = (\d+)/gm)].map(([,n,e,h,_])=>({label:e,group:I.findIndex(v=>v.id===n)+1,fine:Number(h),minutes:Number(_)})),E=[...P.slice(P.indexOf("Config.Prisons")).matchAll(/^ {8}label = "([^"]+)"/gm)].map(([,n],e)=>({label:n,most:e?20:0,enable:!0})),H={groups:I.map(n=>n.label),charges:G,prisons:E,stars:o("none")?{}:[1,16,23,19,18,24,4,9,25,20],charge:{distance:5,most:5,fine:1e6,change:{least:50,most:150}},jail:{least:5,most:120,reason:3,run:o("run")},wanted:{days:[1,3,7,30,0],usual:3,reason:3,watch:!0},locale:L,kinds:$,scale:Number(b.get("scale")??1),results:[1,2,3,4],ends:["caught","fined","nobody","false","expired","late","script"],history:!0,latest:5,cards:!0,officers:!0,picture:!1,muted:[4],hold:"Alt",most:4,side:"right",top:8,full:6,card:{place:b.get("place")??"right",bottom:6,photo:!0}},w=()=>Math.floor(Date.now()/1e3),a=w(),y=["Vespucci Boulevard","Route 68","Elgin Avenue","Joshua Road","Strawberry Avenue","Alta Street","Grove Street"],m=o("none")?[]:[{id:1,n:1,kind:3,title:l("Fuse box","ลักตู้ไฟ"),street:y[0],x:-700,y:-900,at:a-42,till:a+258,count:1},{id:2,n:2,kind:2,title:o("long")?l("Robbery of the savings bank at the northern harbour","ปล้นธนาคารออมทรัพย์สาขาท่าเรือฝั่งเหนือและร้านค้าข้างเคียง"):void 0,street:y[1],x:420,y:2680,at:a-118,till:a+182,count:3,by:o("long")?f:"Marisa Quinn",phone:"081 552 0147",weapon:l("Pool cue","ไม้พูล"),note:o("long")?l("Two people in dark clothes, one of them went to the back entrance","คนร้ายสองคนใส่ชุดดำ คนหนึ่งเดินอ้อมไปทางประตูหลัง"):void 0},{id:3,n:3,kind:1,street:y[2],x:220,y:-320,at:a-400,till:a+1500,count:1,crew:o("caller")?[1]:[21],by:"Theo Lang",call:"police"},{id:4,n:4,kind:4,title:l("Shop break-in","งัดร้านค้า"),street:y[3],x:1900,y:3300,at:a-700,till:a+1200,count:1,crew:[22,23]}],N=[{id:1,name:"Kit Arden"},{id:21,name:"Nora Vance",case:3},{id:22,name:o("long")?f:"Joel Reyes",case:4},{id:23,name:"Mara Holt",case:4}],J=[1,-200,-1e3,20,21,700,100,330,22,1300,2500,200,23,1500,2900,80];if(o("many"))for(let n=0;n<56;n+=1)m.push({id:100+n,n:5+n,kind:n%4+1,street:y[n%7],x:-1200+n*397%2600,y:n%3?-2e3+n*263%2200:1600+n*311%1900,at:a-n*5,till:a+300-n*5,count:1}),n<30&&(N.push({id:200+n,name:`Officer ${n+1}`}),J.push(200+n,-1e3+n*431%2500,-1800+n*287%5200,n*40));o("mine")&&Object.assign(m[1],{crew:[1,21],till:a+1500});const R=[["Mara Holt"],["Kit Arden"],["Joel Reyes","Nora Vance"],["Nora Vance"],void 0],x={"Mara Holt":1,"Kit Arden":2,"Joel Reyes":3,"Nora Vance":4},U=[1,3,4,2,5],C=Array.from({length:o("none")?0:130},(n,e)=>({id:9e3-e,at:a-900-e*2900,kind:e%4+1,title:e%6===2?l("Cable theft","ลักสายไฟ"):void 0,street:y[e*3%7],x:0,y:0,result:U[e%5],crew:R[e%5],who:R[e%5]?.map(h=>x[h])})),d=86400,F=o("none")?[]:[{id:31,name:o("long")?f:"Dex Rowan",cuffed:!0,times:3},{id:32,name:"Ivy Marsh",cuffed:!0,wanted:1,times:6,owed:57e3},{id:33,name:"Pim Hollis"},...o("many")?Array.from({length:7},(n,e)=>({id:40+e,name:`Suspect ${e+1}`,cuffed:e%2===0,wanted:e%3===0?2:void 0,times:e})):[]],j=o("none")?[]:[{who:1,id:41,name:o("long")?f:"Cole Harker",place:1,charges:[1,16,24],left:2280,total:3e3,since:a-720,by:"Mara Holt"},{who:2,id:42,name:"Lena Frost",place:2,charges:[4],left:365,total:900,since:a-540,by:"Kit Arden"},{who:3,id:43,name:"Bram Osei",place:1,charges:[19],left:1320,total:3600,since:a-2280,by:o("long")?f:"Joel Reyes"},{who:4,id:44,name:"Sia Quill",place:2,charges:["old_law"],left:112,total:300,since:a-190},{who:5,name:"Owen Pike",place:1,charges:[18],left:1020,total:1200,since:a-d,by:"Mara Holt"},...o("many")?Array.from({length:70},(n,e)=>({who:60+e,id:e%3?60+e:void 0,name:`Prisoner ${e+1}`,place:e%2+1,charges:[e%32+1,3],left:60+e*40,total:3600,since:a-e*300,by:"Kit Arden"})):[]],k=o("none")?[]:[{who:11,name:"Ivy Marsh",kind:1,reason:l("Bank robbery","ปล้นธนาคาร"),till:a+2*d-400},{who:12,id:31,name:o("long")?f:"Dex Rowan",kind:2,reason:o("long")?l("Drove away from officers several times and was seen near the harbour","ขับหนีหลายครั้ง และมีคนเห็นแถวท่าเรือฝั่งเหนือเมื่อคืน"):l("Drove away several times","ขับหนีหลายครั้ง")},{who:13,name:"Otis Vane",kind:1,reason:l("Attacked an officer","ทำร้ายตำรวจ"),till:a+5*d},{who:14,name:"June Albright",kind:2,reason:l("False reports","แจ้งเท็จบ่อย"),till:a+5e3},{who:15,id:33,name:"Pim Hollis"},{who:16,name:"Owen Pike"},...o("many")?Array.from({length:24},(n,e)=>({who:100+e,name:`Citizen ${e+1}`})):[]],Q=n=>n===15?[]:[{id:900,kind:1,at:a-300,charges:[1,16,24],fine:57e3,minutes:50,place:1,owed:57e3,bill:71,by:"Mara Holt"},{id:890,kind:3,at:a-2*d,charges:[],minutes:4,by:"Kit Arden",note:l("Helped with another case","ช่วยให้ข้อมูลคดีอื่น")},{id:880,kind:1,at:a-4*d,charges:[23],fine:2e3,minutes:10,place:2,paid:2e3,bill:60,by:"Kit Arden"},{id:870,kind:1,at:a-7*d,charges:[18],fine:2e4,minutes:20,place:1,paid:12e3,owed:8e3,bill:51,by:o("long")?f:"Joel Reyes"},{id:860,kind:1,at:a-15*d,charges:[25],fine:8e3,paid:3e3,by:"Nora Vance"},{id:850,kind:1,at:a-20*d,charges:[31],fine:2e3,bill:40,by:"Nora Vance"},...o("many")?Array.from({length:90},(e,h)=>({id:800-h,kind:1,at:a-(21+h)*d,charges:[h%32+1],fine:1e3*(h+1),minutes:10,place:1,paid:1e3*(h+1),bill:30,by:"Kit Arden"})):[]],q={gang:{name:"Ivy Marsh",birth:"02/07/2001",sex:"f",height:168,job:l("Taxi driver","คนขับแท็กซี่"),groups:[{tag:"HBR",name:"Harbour",color:"#2f6fd0"}],logo:"data:image/svg+xml,"+encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><path d="M50 4 96 30v40L50 96 4 70V30z" fill="#2f6fd0"/><path d="M50 22v54M30 52a20 22 0 0 0 40 0M38 34h24" stroke="#fff" stroke-width="9" fill="none"/></svg>')},tag:{name:"Cole Harker",birth:"1999-10-08",sex:"m",height:181,job:l("Mechanic","ช่างยนต์"),groups:[{tag:"HWK",name:"Harbour Hawks",color:"#ff8a3d"}]},both:{name:o("long")?f:"Pim Hollis",birth:"19/01/1996",sex:"m",height:176,job:o("long")?l("Senior mechanic of the northern workshop","หัวหน้าช่างอาวุโสประจำอู่ซ่อมรถฝั่งเหนือ"):l("Fisher","ชาวประมง"),groups:[{tag:"NLS",name:o("long")?l("The Neon Lotus Brotherhood of the East","สมาคมดอกบัวนีออนแห่งฝั่งตะวันออก"):"Neon Lotus",color:"#d63ad0"},{tag:"EMB",name:"Ember",color:"#ff7a3d"}]},none:{name:"Lena Frost",birth:"30/05/2003",sex:"f",height:162,groups:[]}};function Z(n){const e=(t,r)=>n({action:t,value:r}),h=t=>e("board",{now:w(),...t}),_=o("slow")?1500:60,v=N[0];let S=0;const Y={suspects:()=>({rows:F}),charge:({targets:t})=>({done:t.split(",").length}),prisoners:()=>({rows:j.map(t=>({...t}))}),shorten({who:t,minutes:r}){const i=j.find(s=>s.who===t);return i.left=Math.max(0,i.left-r*60),{ok:!0}},free({who:t}){return j.splice(j.findIndex(r=>r.who===t),1),{ok:!0}},people({text:t="",kind:r}){const i=k.filter(s=>(!r||s.kind===r)&&s.name.toLowerCase().includes(t.toLowerCase()));return{rows:i.slice(0,30).map(s=>({...s})),counts:[1,2].map(s=>k.filter(c=>c.kind===s).length),more:i.length>30||o("many")}},person({who:t,before:r}){const i=Q(t),s=r?i.filter(u=>u.id<r):i,c=k.find(u=>u.who===t),T=c.kind?[{kind:c.kind,reason:c.reason,at:a-6*d,by:"Nora Vance",till:c.till}]:[];return{rows:s.slice(0,40),more:s.length>40,person:{name:c.name,birth:"14/03/1998",sex:"m",job:l("Mechanic","ช่างยนต์"),phone:"081 552 0156",left:t===16?1020:void 0},wanted:T,totals:{times:i.filter(u=>u.kind===1).length,jailed:i.length?3:0,fines:i.length?87e3:0,owed:i.length?65e3:0}}},warrant({who:t,kind:r,reason:i,days:s}){return Object.assign(k.find(c=>c.who===t),{kind:r,reason:i,till:H.wanted.days[s-1]?w()+H.wanted.days[s-1]*d:void 0}),{ok:!0}},lift({who:t}){return Object.assign(k.find(r=>r.who===t),{kind:void 0,reason:void 0,till:void 0}),{ok:!0}}};V({near(t){clearTimeout(S),t&&(S=setTimeout(()=>e("near",F.map(r=>r.id).join(",")),30))},async page(t,r){if(await new Promise(g=>setTimeout(g,_)),o("broken"))return null;if(t!=="history")return Y[t](r);const{kind:i,mine:s,who:c,ended:T}=r,u=s?"Kit Arden":Object.keys(x).find(g=>x[g]===c),M=C.filter(g=>(!i||g.kind===i)&&(!u||g.crew?.includes(u))&&(!T||g.at<T));return{rows:M.slice(0,40),more:M.length>40}},op(t,r,i){const s=m.find(c=>r?c.id===r:c.crew?.includes(1));setTimeout(()=>{t==="take"&&Object.assign(s,{crew:[...s.crew??[],1],till:w()+1800}),t==="leave"&&Object.assign(s,{crew:s.crew.filter(c=>c!==1)}),v.case=t==="take"?s.id:void 0,t==="finish"?(m.splice(m.indexOf(s),1),C.unshift({...s,id:9999,at:w(),result:i,crew:["Kit Arden"],who:[2]}),h({over:[s.id],officers:[{...v}],latest:C.slice(0,5)})):h({cases:[{...s}],officers:[{...v}]})},60)}});const B=()=>({full:!0,now:w(),cases:m,officers:N,moves:J,latest:C.slice(0,5),me:{id:1,board:!0,take:!0,history:!o("low"),charge:!0,change:!o("low"),case:!0,jail:!0,prisoners:!0,release:!o("low"),records:!0,wanted:!o("low")}}),p=b.get("screen")??"board";K.view=b.get("view")??"board",window.mock={send:e,open:()=>e("board",B()),close:()=>e("board",!1)},p==="board"&&setTimeout(()=>window.mock.open(),80),p==="jail"&&e("jail",{place:o("long")?f:E[0].label,left:2292,total:3e3,charges:o("none")?{}:[1,16,24]}),p==="chase"&&e("count",{what:"chase",seconds:10}),p==="curfew"&&e("count",{what:"curfew",seconds:15}),p==="card"&&e("card",q[b.get("card")??"gang"]),p==="alerts"&&((o("many")?m.slice(0,5):m.slice(0,2)).forEach((r,i)=>e("alert",{...r,meters:640+i*2780,ms:2e4})),o("holding")&&e("holding",!0),o("taken")&&setTimeout(()=>e("alertTaken",{id:2,name:"Nora Vance"}),500))}export{H as config,Z as play};
