--@ Every part has its own switch. false takes it out: no key, no loop, and the server refuses it
Config.Features = {
    --@ Radio channels and the key for them
    radio = true,

    --@ Calls, for phones
    calls = true,

    --@ The key that goes through the ranges. Without it everybody has Config.StartRange, scripts can still change it
    range = true,

    --@ The key that turns the own microphone off
    mute = true,

    --@ The sound when somebody starts and stops talking on the radio. Players can turn it off for themselves
    clicks = true,

    --@ The radio and the phone sound like a radio and a phone
    effects = true,

    --@ The hand goes to the shoulder while talking on the radio
    animation = true,

    --@ The small plate with the range, the channel and the microphone. It hides while raven_hud shows the range
    plate = true,

    --@ Who watches somebody else, or looks through another camera, hears what is near them
    spectate = true,

    --@ A second key for push to talk
    second = true,

    --@ /setvoiceintent music turns the noise filter of the game off for the own microphone
    intent = true,

    --@ /vol 40, /vol radio 40, /vol call 40 and /vol clicks 10
    volume = true,

    --@ /muteply <id> [seconds] for staff. Needs the ace command.muteply
    muteply = true,

    --@ Names of the others on a channel go along, for scripts that read them from the old events. raven_radiolist does not need it
    names = false,
}
