const e=`--@ Everything a player reads. The keys on the left stay as they are
Config.Locale = {
    --@ The plate. The ranges by their number, a range a script added shows its own name
    range_1 = "Whisper",
    range_2 = "Normal",
    range_3 = "Shout",
    custom = "Set",
    muted = "Muted",
    radio = "Radio",
    call = "Call",

    --@ The settings of the game
    key_range = "Voice: how far it goes",
    key_mute = "Voice: microphone off and on",
    key_radio = "Voice: talk on the radio",
    key_second = "Voice: second push to talk",

    --@ Notices
    mute_on = "Your microphone is off",
    mute_off = "Your microphone is on",
    radio_muted = "Your microphone is off, turn it on to use the radio",
    radio_refused = "You cannot join this channel",
    staff_muted = "Staff muted you for %s seconds",
    staff_unmuted = "You can talk again",
    volume_set = "Volume: %s %%",
    volume_radio = "Radio volume: %s %%",
    volume_call = "Call volume: %s %%",
    volume_clicks = "Volume of the clicks: %s %%",
    volume_help = "Use /vol 0 to 100, or /vol radio, call or clicks and a number",

    --@ Help in the chat
    help_volume = "How loud the radio and calls are",
    help_volume_what = "radio, call or clicks. Leave it out for radio and calls",
    help_volume_much = "0 to 100",
    help_intent = "How your microphone is treated",
    help_intent_what = "speech with a noise filter, music without",
    help_muteply = "Mutes a player, or lets them talk again",
    help_muteply_id = "Id of the player",
    help_muteply_seconds = "For how many seconds",
}
`;export{e as default};
