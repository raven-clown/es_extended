--@ Every text of raven_council. The same file on server and client

Config.Locale = {
    --@ Why something did not work
    not_now = "That is not possible right now",
    not_ready = "Community service is still being loaded, try again in a moment",
    no_right = "Your grade can not do that",
    not_self = "You can not do that to yourself",
    nobody = "Nobody is close enough",
    no_player = "There is nobody with that id",
    too_far = "They are too far away",
    is_down = "They are down",
    bad_count = "That has to be between %d and %d tasks",
    no_reason = "Write a reason first",
    bad_place = "There is no such place",
    has_service = "They have community service already",
    is_full = "They have as much as anybody can have",
    no_service = "They have no community service any more",
    no_menu = "There is no menu on this server",

    --@ While they work
    on_foot = "Get out of the vehicle first",
    not_there = "Go to the rubbish first",
    too_fast = "Not so fast, that one did not count",
    stopped = "You stopped, that one does not count",

    --@ What happened. First the council, then whoever has the service
    given = "%s has community service now, %d to do",
    added = "%s got %d more, %d left",
    removed = "%s got %d off, %d left",
    cancelled = "The community service of %s is over",
    you_got = "Community service, %d to do. Reason: %s",
    you_go_on = "Your community service goes on, %d left",
    you_added = "%d more to do, %d left",
    you_removed = "%d taken off, %d left",
    you_cancelled = "Your community service was ended",
    you_done = "Your community service is done",
    brought_back = "You can not leave before you are done",

    --@ On the screen during the service. <b> is bold
    text_there = "[%s] Pick up the rubbish, <b>%d</b> of %d left",
    text_go = "Go to the rubbish on your map, <b>%d</b> of %d left",
    working = "Picking up rubbish",
    blip = "Rubbish",

    --@ The menu of the council
    menu_title = "City council",
    menu_service = "Community service",
    menu_active = "%d working",
    menu_bill = "Write a bill",
    menu_gangs = "Gangs",
    menu_agency = "Agency",

    --@ Community service in the menu
    service_title = "Community service",
    service_near = "Somebody close by",
    service_people = "%d here",
    service_id = "Server id",
    service_history = "History",
    service_left = "%d left",
    service_away = "%d left, away",
    near_title = "Close by",
    near_id = "ID %d",
    ask_id = "Server id of the player",

    give_title = "Service for %s",
    give_count = "Tasks",
    give_place = "Place",
    give_any = "Any",
    give_reason = "Reason",
    give_none = "None yet",
    give_send = "Give it",
    ask_reason = "Reason, the player reads it",

    person_left = "Left",
    person_of = "%d of %d",
    person_reason = "Reason",
    person_by = "Ordered by",
    person_place = "Place",
    person_add = "Add tasks",
    person_remove = "Take tasks off",
    person_cancel = "End it now",

    sure_title = "End it for %s?",
    sure_yes = "End it",
    sure_no = "Go back",

    history_title = "Community service, history",
    history_when = "When",
    history_who = "Who",
    history_what = "What",
    history_by = "By",
    history_reason = "Reason",
    history_more = "Older ones",
    history_script = "Script",
    history_given = "Given: %d",
    history_added = "Added: %d",
    history_removed = "Taken off: %d",
    history_cancelled = "Ended, %d left",
    history_done = "Done: %d",
    --@ How a moment is written: {day}, {month}, {year}, {hour} and {minute}
    history_date = "{day}.{month}. {hour}:{minute}",

    --@ In the settings of the game
    key_menu = "Council: open the menu",
    key_service = "Council: community service",
    key_work = "Community service: pick up rubbish",
}
