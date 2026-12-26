import{u as E}from"./index-C_p0svch.js";const C=`--@ The board of cases: what was reported, who goes there and how it ended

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
`,N=`--@ Every text of raven_police. The same file on server and client, and in the page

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

    --@ The menu
    menu_title = "Police",
    menu_card = "Identity card",
    menu_cuff = "Handcuffs",
    menu_escort = "Walk along",
    menu_vehicle = "Into or out of a vehicle",
    menu_search = "Search",
    menu_owner = "Owner of the vehicle",
    menu_impound = "Impound the vehicle",
    menu_board = "Cases",
    menu_agency = "Agency",
    menu_waiting = "%d waiting",

    --@ In the key settings of the game
    key_menu = "Police: menu",
    key_cuff = "Police: handcuffs",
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

        born = "Born",
        body = "Sex, height",
        m = "Male",
        f = "Female",
        cm = "{n} cm",
        job = "Job",
    },
}
`,S=e=>Object.fromEntries([...e.matchAll(/^\s*(?:\["(\w+)"\]|(\w+))\s*=\s*"((?:[^"\\]|\\.)*)",/gm)].map(([,n,d,w])=>[n??d,w])),M=S(N.slice(N.indexOf("ui = {"))),F=[...C.slice(C.indexOf("Config.Kinds")).matchAll(/^\s*\{ id = "\w+", label = "([^"]+)"/gm)].map(([,e])=>e),P=/[ก-๛]/.test(M.title),a=(e,n)=>P?n:e,_=a("Maximiliana Featherstonehaugh-Montgomery","เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล"),g=new URLSearchParams(location.search),o=e=>g.has(e),J={locale:M,kinds:F,scale:Number(g.get("scale")??1),results:[1,2,3,4],ends:["caught","fined","nobody","false","expired","late","script"],history:!0,latest:5,cards:!0,officers:!0,picture:!1,muted:[4],hold:"Alt",most:4,side:"right",top:8,full:6,card:{place:g.get("place")??"right",bottom:6,photo:!0}},m=()=>Math.floor(Date.now()/1e3),t=m(),f=["Vespucci Boulevard","Route 68","Elgin Avenue","Joshua Road","Strawberry Avenue","Alta Street","Grove Street"],c=o("none")?[]:[{id:1,n:1,kind:3,title:a("Fuse box","ลักตู้ไฟ"),street:f[0],x:-700,y:-900,at:t-42,till:t+258,count:1},{id:2,n:2,kind:2,title:o("long")?a("Robbery of the savings bank at the northern harbour","ปล้นธนาคารออมทรัพย์สาขาท่าเรือฝั่งเหนือและร้านค้าข้างเคียง"):void 0,street:f[1],x:420,y:2680,at:t-118,till:t+182,count:3,by:o("long")?_:"Marisa Quinn",phone:"081 552 0147",weapon:a("Pool cue","ไม้พูล"),note:o("long")?a("Two people in dark clothes, one of them went to the back entrance","คนร้ายสองคนใส่ชุดดำ คนหนึ่งเดินอ้อมไปทางประตูหลัง"):void 0},{id:3,n:3,kind:1,street:f[2],x:220,y:-320,at:t-400,till:t+1500,count:1,crew:[21],by:"Theo Lang"},{id:4,n:4,kind:4,title:a("Shop break-in","งัดร้านค้า"),street:f[3],x:1900,y:3300,at:t-700,till:t+1200,count:1,crew:[22,23]}],v=[{id:1,name:"Kit Arden"},{id:21,name:"Nora Vance",case:3},{id:22,name:o("long")?_:"Joel Reyes",case:4},{id:23,name:"Mara Holt",case:4}],O=[1,-200,-1e3,20,21,700,100,330,22,1300,2500,200,23,1500,2900,80];if(o("many"))for(let e=0;e<56;e+=1)c.push({id:100+e,n:5+e,kind:e%4+1,street:f[e%7],x:-1200+e*397%2600,y:e%3?-2e3+e*263%2200:1600+e*311%1900,at:t-e*5,till:t+300-e*5,count:1}),e<30&&(v.push({id:200+e,name:`Officer ${e+1}`}),O.push(200+e,-1e3+e*431%2500,-1800+e*287%5200,e*40));o("mine")&&Object.assign(c[1],{crew:[1,21],till:t+1500});const A=[["Mara Holt"],["Kit Arden"],["Joel Reyes","Nora Vance"],["Nora Vance"],void 0],k={"Mara Holt":1,"Kit Arden":2,"Joel Reyes":3,"Nora Vance":4},R=[1,3,4,2,5],y=Array.from({length:o("none")?0:130},(e,n)=>({id:9e3-n,at:t-900-n*2900,kind:n%4+1,title:n%6===2?a("Cable theft","ลักสายไฟ"):void 0,street:f[n*3%7],x:0,y:0,result:R[n%5],crew:A[n%5],who:A[n%5]?.map(d=>k[d])})),L={gang:{name:"Ivy Marsh",birth:"02/07/2001",sex:"f",height:168,job:a("Taxi driver","คนขับแท็กซี่"),groups:[{tag:"HBR",name:"Harbour",color:"#2f6fd0"}],logo:"data:image/svg+xml,"+encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><path d="M50 4 96 30v40L50 96 4 70V30z" fill="#2f6fd0"/><path d="M50 22v54M30 52a20 22 0 0 0 40 0M38 34h24" stroke="#fff" stroke-width="9" fill="none"/></svg>')},tag:{name:"Cole Harker",birth:"1999-10-08",sex:"m",height:181,job:a("Mechanic","ช่างยนต์"),groups:[{tag:"HWK",name:"Harbour Hawks",color:"#ff8a3d"}]},both:{name:o("long")?_:"Pim Hollis",birth:"19/01/1996",sex:"m",height:176,job:o("long")?a("Senior mechanic of the northern workshop","หัวหน้าช่างอาวุโสประจำอู่ซ่อมรถฝั่งเหนือ"):a("Fisher","ชาวประมง"),groups:[{tag:"NLS",name:o("long")?a("The Neon Lotus Brotherhood of the East","สมาคมดอกบัวนีออนแห่งฝั่งตะวันออก"):"Neon Lotus",color:"#d63ad0"},{tag:"EMB",name:"Ember",color:"#ff7a3d"}]},none:{name:"Lena Frost",birth:"30/05/2003",sex:"f",height:162,groups:[]}};function W(e){const n=(r,i)=>e({action:r,value:i}),d=r=>n("board",{now:m(),...r}),w=o("slow")?1500:60,b=v[0];E({async page(r,{kind:i,mine:u,who:s,ended:l}){if(await new Promise(h=>setTimeout(h,w)),o("broken"))return null;const T=u?"Kit Arden":Object.keys(k).find(h=>k[h]===s),x=y.filter(h=>(!i||h.kind===i)&&(!T||h.crew?.includes(T))&&(!l||h.at<l));return{rows:x.slice(0,40),more:x.length>40}},op(r,i,u){const s=c.find(l=>i?l.id===i:l.crew?.includes(1));setTimeout(()=>{r==="take"&&Object.assign(s,{crew:[...s.crew??[],1],till:m()+1800}),r==="leave"&&Object.assign(s,{crew:s.crew.filter(l=>l!==1)}),b.case=r==="take"?s.id:void 0,r==="finish"?(c.splice(c.indexOf(s),1),y.unshift({...s,id:9999,at:m(),result:u,crew:["Kit Arden"],who:[2]}),d({over:[s.id],officers:[{...b}],latest:y.slice(0,5)})):d({cases:[{...s}],officers:[{...b}]})},60)}});const H=()=>({full:!0,now:m(),cases:c,officers:v,moves:O,latest:y.slice(0,5),me:[1,!0,!o("low")]}),p=g.get("screen")??"board";window.mock={send:n,open:()=>n("board",H()),close:()=>n("board",!1)},p==="board"&&setTimeout(()=>window.mock.open(),80),p==="card"&&n("card",L[g.get("card")??"gang"]),p==="alerts"&&((o("many")?c.slice(0,5):c.slice(0,2)).forEach((i,u)=>n("alert",{...i,meters:640+u*2780,ms:2e4})),o("holding")&&n("holding",!0),o("taken")&&setTimeout(()=>n("alertTaken",{id:2,name:"Nora Vance"}),500))}export{J as config,W as play};
