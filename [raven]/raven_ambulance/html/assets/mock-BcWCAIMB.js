const h=`--@ Every text of raven_ambulance. The same file on server and client, and in the page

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

--@ The screen while a player is down. {n} and {all} are numbers, {time} is minutes and seconds, {money} an amount. They can stand anywhere
Config.Locale.ui = {
    --@ Above the big number
    until_up = "You are down and get up in",
    waiting = "You are down for",
    until_back = "You can respawn in",
    ready = "Now",
    nearest_medic = "The nearest medic",
    meters = "{n} m",
    kilometers = "{n} km",
    --@ In its place on the right
    call_first = "Call a medic to get help",
    no_medics = "No medic is on duty",
    called = "The medics know where you are",

    call = "Call a medic",
    call_note = "They see where you are",
    call_again = "Call a medic again",
    gang = "Call the gang",
    gang_note = "Sends your place to {n} members",
    move = "Free the body",
    move_note = "When you are stuck",
    giveup = "Give up",
    giveup_note = "Hold, the hospital takes {money}",
    giveup_free = "Hold, you wake up at a hospital",
    --@ Under a button that has to wait
    again = "Possible in {time}",

    respawn = "Respawn",
    respawn_note = "Back into the event",
    help = "Ask the team",
    help_note = "They see where you are",
    help_near = "The nearest is {n} m away",
    leave = "Leave the event",
    leave_note = "Hold to leave",
    leave_fee = "Hold, costs {money}",
    custom = "Choose",
    votes = "{n} of {all}",

    ends = "Ends in",
    team = "Your team",
    alive = "{n} of {all}",
    lives = "Respawns left: {n}",
    no_lives = "No respawns left",

    killed_by = "Taken down by",
    left_health = "{n} % health left",
    watching = "You watch",
    own = "Yourself",
    nearest = "The nearest teammate",
    alone = "Nobody of your team stands",
}
`,_=h.indexOf("Config.Locale.ui"),m=Object.fromEntries([...h.slice(_).matchAll(/^\s*(\w+)\s*=\s*"((?:[^"\\]|\\.)*)",/gm)].map(([,n,a])=>[n,a])),g=/[ก-๛]/.test(m.call),t=(n,a)=>g?a:n,d=t("Maximiliana Featherstonehaugh-Montgomery","เมธัสวรรณลักษณ์ กาญจนพิสุทธิ์วรกุล"),c=new URLSearchParams(location.search),e=n=>c.has(n),s=(n,a)=>Number(c.get(n)??a),p={locale:m,currency:"$",scale:s("scale",1),line:1500,giveup:3e3},y={call:"G",gang:"Y",move:"X",leave:"T",respawn:"E",vote:"F",back:"A",next:"D"},o=(n,a,l)=>({kind:n,key:a,wait:0,hold:0,on:!0,fee:0,...l}),r=e("long"),i={keys:y,left:s("left",1906),since:e("wait")?40:794,called:e("called")||e("near"),medics:!e("nomedic"),members:e("nogang")?0:11,call:e("called")||e("near")?112:0,ring:0,giveup:e("wait")?140:0,move:!0,canCall:!0,moveIn:0,watch:!1};e("noexpire")&&(i.left=!1);const w={line:()=>({...i,style:"line"}),ring:()=>({...i,style:"ring",since:4,left:!1,move:!1,giveup:!1,members:0,mode:{label:r?t("The great airdrop of the northern harbour and all its islands","ศึกชิงกล่องเสบียงกลางอ่าวท่าเรือฝั่งเหนือและหมู่เกาะรอบนอกทั้งหมด"):"Airdrop",style:"ring",ends:200,lives:e("nolives")?0:2,watch:!1,team:!0,call:e("many"),actions:[o("respawn","respawn",{wait:e("ready")?0:s("back",10),note:t("At the meeting point of your team, full health","วาปไปจุดรวมพลของทีม เลือดเต็ม")}),o("help",e("many")?"vote":"call"),o("leave","leave",{hold:3}),...e("many")?[o("custom","gang",{label:t("Drop your bag","ทิ้งกระเป๋า"),note:"",count:[1,3]})]:[]]}}),battle:()=>({...i,style:"battle",since:4,left:!1,move:!1,giveup:!1,members:0,watch:!0,killer:r?d:"Aruni Page",weapon:t("Knuckle duster","ไม้พูล"),health:34,mode:{label:"Battle",style:"battle",watch:!0,team:!0,call:!1,actions:[o("help","respawn",{label:t("Ask for a revive","ขอชุบ")}),o("custom","vote",{label:t("Vote to give up this round","โหวตยอมแพ้รอบนี้"),count:[1,3]}),o("leave","leave",{hold:3,label:t("Leave the match","ออกจากแมตช์")})]}})};function v(n){const a=c.get("screen")??"line",l=u=>n({action:"show",view:{...w[a](),...u}});window.mock={take:n,show:l},!e("closed")&&(l(),e("near")&&n({action:"near",value:s("near",640)}),a!=="line"&&n({action:"team",value:{alive:4,all:5,name:r?d:"Ivy Marsh",meters:a==="ring"?26:18}}),a==="battle"&&n({action:"watch",value:r?d:"Ivy Marsh"}))}export{p as config,v as play};
