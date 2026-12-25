--@ The world chat: posts everybody in the city reads, under the name and picture of the profile. There is no account to make.
--@ To have none set enable = false at "feed" in config.apps.lua. Its parts are in config.features.lua
Config.Feed = {
    --@ Letters and pictures of one post
    length = 280,
    pictures = 4,
    --@ Posts and answers that load at once
    page = 15,
    answers = 30,

    --@ Seconds between two posts of one player, answers count too, and how many of each they can write within an hour
    gap = 10,
    posts = 20,
    replies = 90,
    --@ The same text again within so many minutes
    same = { times = 2, within = 30 },
    --@ Likes, reposts and follows, and reports, within an hour
    marks = 300,
    reports = 10,

    --@ A repost brings the post to the top for everybody. The same post comes up again after so many minutes at the earliest
    again = 30,

    --@ Seconds until readers hear there are new posts, and in which likes are put together into one notification
    fresh = 5,
    collect = 20,

    --@ People one player can follow, and names that load at once in the lists of them
    follows = 500,
    names = 40,
    --@ Close friends of one player
    close = 100,

    --@ People one player can hide from their own feed
    hidden = 200,

    --@ Groups of the core that can delete every post on their phone
    staff = { "admin", "superadmin" },

    --@ Days until a post is deleted, counted from the last time it came up. 0 = never
    keep = 30,
}
