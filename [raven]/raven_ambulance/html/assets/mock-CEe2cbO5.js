const c=`--@ Every text of raven_ambulance. The same file on server and client, and in the page

Config.Locale = {
    --@ Why something did not work
    not_now = "That is not possible right now",
    busy = "Somebody is busy with that already",
    not_down = "They are not down",
    is_down = "They are down and need more than that",
    in_event = "They are in an event, medics are not needed there",
    too_early = "That is not possible yet",
    no_lives = "You have no lives left",
    no_medic = "No medic is on duty",
    call_wait = "You called already, wait a moment",
    no_radio = "You have nothing to call them with",
    no_gang = "Nobody of your gang is here",
    not_medic = "You are not on duty as a medic",
    not_self = "You can not treat yourself",
    nobody = "Nobody is close enough",
    too_far = "You are too far away",
    no_item = "You need %s",
    not_hurt = "Nobody is hurt here",
    not_needed = "They do not need that",
    gather_wait = "Wait a moment before you do that again",
    no_money = "You need $%s in cash",
    medic_here = "A medic is on duty, ask them",
    cancelled = "Cancelled",
    no_menu = "There is no menu on this server",

    --@ What happened
    called_medic = "The medics were called",
    called_gang = "Your gang was called",
    call_medic = "%s needs a medic",
    call_gang = "%s is down and calls the gang",
    call_team = "%s needs help",
    helped = "%s helped you",
    done_revive = "They are back",
    done_group = "%d people are back",
    done_heal = "Their wounds are treated",
    done_saline = "The drip is empty",
    done_gather = "%d bodies laid together",
    done_desk = "Your wounds are treated",
    fee_cash = "$%d was taken for the treatment",
    time_left = "You get up in %s",

    --@ Bills
    fee_medic = "Medical treatment",
    fee_group = "Medical treatment",
    fee_heal = "Wound care",
    fee_saline = "Saline drip",
    fee_giveup = "Transport to a hospital",
    fee_expired = "Medical treatment",
    fee_desk = "Wound care",

    --@ The menu of medics
    menu_title = "Medics",
    menu_revive = "Bring back",
    menu_group = "Bring back everybody close",
    menu_heal = "Treat wounds",
    menu_saline = "Saline drip",
    menu_card = "Identity card",
    menu_bill = "Write a bill",
    menu_carry = "Pick up",
    menu_drop = "Put down",
    menu_gather = "Lay bodies together",
    menu_price = "Where is the patient",
    menu_meters = "%d meters",
    menu_none = "None left",
    key_menu = "Medics: open the menu",
    desk_text = "Treat your wounds for $%s",

    --@ The identity card
    card_title = "Identity card",
    card_name = "Name",
    card_job = "Job",
    card_birth = "Born",
    card_sex = "Sex",
    card_height = "Height",
    card_m = "Male",
    card_f = "Female",
    card_cm = "%d cm",

    --@ What the medic does
    work_revive = "Bringing them back",
    work_group = "Bringing everybody back",
    work_heal = "Treating their wounds",
    work_saline = "Setting a drip",
    work_desk = "Treating your wounds",

    --@ Blips
    blip_medic = "Needs a medic",
    blip_gang = "Gang member down",
    blip_team = "Needs help",

    --@ Keys in the settings of the game
    key_call = "Down: call a medic",
    key_gang = "Down: call the gang",
    key_move = "Down: free the body",
    key_leave = "Down: give up or leave",
    key_respawn = "Down: respawn",
    key_vote = "Down: vote",
    key_back = "Down: previous teammate",
    key_next = "Down: next teammate",
}

--@ The screen while a player is down. {n} and {all} are numbers, {time} is minutes and seconds. They can stand anywhere
Config.Locale.ui = {
    --@ Above the numbers, keep them short
    until_up = "You get up in",
    waiting = "Down for",
    on_duty = "Medics on duty",
    nearest_medic = "Nearest medic",
    people = "{n}",
    meters = "{n} m",
    kilometers = "{n} km",

    --@ The buttons
    call = "Call a medic",
    gang = "Call the gang",
    move = "Free the body",
    giveup = "Give up",
    --@ Behind giving up while it has to wait
    again = "in {time}",
    respawn = "Respawn",
    help = "Ask the team",
    leave = "Leave the event",
    custom = "Choose",
    votes = "{n}/{all}",

    --@ An event
    until_back = "Until you can respawn",
    ready = "You can respawn",
    lives = "Respawns left: {n}",
    no_lives = "No respawns left",
    team = "Team left",
    ends = "Ends in",

    killed_by = "Taken down by",
    watching = "Watching",
    own = "Yourself",
}
`,_=c.indexOf("Config.Locale.ui"),m=Object.fromEntries([...c.slice(_).matchAll(/^\s*(\w+)\s*=\s*"((?:[^"\\]|\\.)*)",/gm)].map(([,n,a])=>[n,a])),w=/[ก-๛]/.test(m.call),t=(n,a)=>w?a:n,h=t("Maximiliana Featherstonehaugh-Montgomery","เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล"),d=new URLSearchParams(location.search),e=n=>d.has(n),l=(n,a)=>Number(d.get(n)??a),v={locale:m,currency:"$",scale:l("scale",1),line:1500,giveup:3e3},y={call:"G",gang:"Y",move:"X",leave:"T",respawn:"E",vote:"F",back:"A",next:"D"},o=(n,a,i)=>({kind:n,key:a,wait:0,hold:0,on:!0,fee:0,...i}),s=e("long"),r={keys:y,left:l("left",1906),since:e("wait")?40:794,called:e("called")||e("near"),medics:e("nomedic")?!1:3,members:e("nogang")?0:11,call:e("called")||e("near")?112:0,ring:0,giveup:e("wait")?140:0,move:!0,canCall:!0,moveIn:0,watch:!1};e("noexpire")&&(r.left=!1);const p={line:()=>({...r,style:"line"}),ring:()=>({...r,style:"ring",since:4,left:!1,move:!1,giveup:!1,members:0,mode:{label:s?t("The great airdrop of the northern harbour and all its islands","ศึกชิงกล่องเสบียงกลางอ่าวท่าเรือฝั่งเหนือและหมู่เกาะรอบนอกทั้งหมด"):"Airdrop",style:"ring",ends:200,lives:e("nolives")?0:2,watch:!1,team:!0,call:e("many"),actions:[o("respawn","respawn",{wait:e("ready")?0:l("back",10),note:s?t("At the meeting point of your team","จุดรวมพลของทีม"):""}),o("help",e("many")?"vote":"call"),o("leave","leave",{hold:3}),...e("many")?[o("custom","gang",{label:t("Drop your bag","ทิ้งกระเป๋า"),note:"",count:[1,3]})]:[]]}}),battle:()=>({...r,style:"battle",since:4,left:!1,move:!1,giveup:!1,members:0,watch:!0,killer:s?h:"Aruni Page",weapon:t("Knuckle duster","ไม้พูล"),health:34,mode:{label:"Battle",style:"battle",ends:200,lives:2,watch:!0,team:!0,call:!1,actions:[o("help","respawn",{label:t("Ask for a revive","ขอชุบ")}),o("custom","vote",{label:t("Give up the round","ยอมแพ้รอบ"),count:[1,3]}),o("leave","leave",{hold:3,label:t("Leave the match","ออกจากแมตช์")})]}})};function f(n){const a=d.get("screen")??"line",i=g=>n({action:"show",view:{...p[a](),...g}});if(window.mock={take:n,show:i},e("closed"))return;i(),e("near")&&n({action:"near",value:l("near",640)});const u=l("late",0);a!=="line"&&setTimeout(n,u,{action:"team",value:{alive:4,all:5,meters:a==="ring"?26:18}}),a==="battle"&&n({action:"watch",value:s?h:"Ivy Marsh"})}export{v as config,f as play};
