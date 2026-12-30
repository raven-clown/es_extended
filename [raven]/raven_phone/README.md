<p align="center"><a href="../../README.md"><img src="../../docs/media/mark.svg" width="72" alt="raven core"></a></p>
<h1 align="center">raven_phone</h1>
<p align="center">A phone with messages, calls, a bank, music, photos and an app store for your own apps.</p>
<p align="center"><a href="#features">Features</a> | <a href="#install">Install</a> | <a href="#config">Config</a> | <a href="#exports">Exports</a> | <a href="#tests">Tests</a> | <a href="CHANGELOG.md">Changelog</a> | <a href="../../README.md">All resources</a></p>

<p align="center"><img src="../../docs/media/ui/phone.webp" width="860" alt="Home screen, messages, bank and music"></p>
<p align="center"><sub>Home screen, messages, bank and music. The names and numbers are samples.</sub></p>

A phone players hold in their hand. It has the apps a phone starts with, takes pictures from outside the game, and other resources put their own apps into its app store.

```lua
exports.raven_phone:notify(playerId, { app = "contacts", title = "Garage", text = "Your car is ready" })
```

## Features

- Lock screen, home screen with pages and a dock, control centre, notifications, search, passcode, dark and light, four colours of the body, six wallpapers
- Messages to one person or a group: text, pictures, places on the map and contact cards, with replies, reactions, forwarding, taking back, and who has read them. A chat can have its own colour, nicknames and pinned messages
- Appointments for one player or a whole chat, with a note and a reminder. Everybody sees them in the time zone of their own computer
- Do not disturb for an hour, until the morning or by a plan for each day of the week, with who may still call and which apps still notify
- The weather outside with the next hours and seven days, when raven_weather follows a real place
- Calls with a second call on hold, merging into one call, a hidden number, and numbers of services that ring at everybody on duty
- Writing to the police, the medics, the mechanics, the council or any other job: one request everybody on duty sees and one of them takes, who gets the way there. The same as a case of raven_police and raven_ambulance
- A page where the people of a service choose for every kind of work notification whether it comes, sounds, vibrates and shows a banner
- Speaker in a call, so people next to the phone hear the others
- People nearby hear a phone ring, quieter with every step away. A silent phone vibrates and is heard by nobody else
- The accounts of the bank with their history, and money for a phone number, a contact or an account. Every payment has a slip
- A contact or the number of an account for somebody nearby, offered to one of them or as a code the others scan. An account can carry the amount that is asked for
- Transfers that repeat every day, week or month, and yes or no to payments that wait for a second person
- The sign of a shop, scanned and paid where the player stands
- Shops of players: a player pins the code of an account to a place for up to a day. Others see small dots while they scan, come closer and pay
- Envelopes with money in a chat, split evenly or at random, first come first served
- Bills of agencies and jobs: what is open and why, paid at once or in part from the accounts that are allowed, and sent to a chat so somebody else can pay
- Money in a chat: send it, ask for it, split a sum in a group and see who paid, or share the number of an account. The slip is written by the server after the bank said yes
- Two clocks on every screen: the time where the player lives and the time in the city
- Pictures by link, with Ctrl and V, or from a file. The server loads a link once, checks it and keeps its own copy
- A camera with the whole screen: selfies with poses, zoom, timer, flash, filters and six shapes
- Pictures in albums and favourites, cut, turned and coloured in the phone, sent to a chat, a post or a story, and a trash they can come back from
- The picture and the name of a profile are what everybody sees who has the number
- Alarms in real time or in the time of the city, timers and a stopwatch. They ring while the phone is put away, and the top of the phone looks out at the edge of the screen
- Apps of other resources: installed and removed by the player, limited to jobs, made of rows or with a web page of their own
- The data belongs to the character. A new phone has the old number and everything on it
- Everything is in `config`: items, numbers, limits, sites, sounds, movements, texts. What is turned off there is nowhere on the phone, and the server refuses it
- Nothing runs on the server while nobody uses a phone, and nothing is drawn while it is put away

- Stories with a picture, words and a song that are gone after a day, private accounts, and close friends
- Music with playlists, on while the phone is put away, and a loudspeaker for the people nearby

## The apps

| App | What it does |
| --- | --- |
| Phone | Calls that came and went, a keypad, and the services of the city to call or to write to |
| Messages | Chats and groups with the picture and name everybody chose. Search, pin, mute for a while, block, report. On duty also the requests to the own service |
| Contacts | The services of the city on top, then names, numbers, notes, pictures and favourites, and the own profile. Shows the name and picture the other person chose |
| World chat | What everybody in the city writes, with up to four pictures. Answers, likes, reposts, following people, a page for each person, stories, private accounts, close friends, hiding somebody, reporting. No account to make, posts have the name and picture of the profile |
| Music | Songs with cover, title and artist, found by name or by a link of YouTube. Playlists, shuffle, repeat, what plays next, and the speaker. It is on the lock screen, in the control centre and at the top of the phone too |
| Photos | The pictures of the player in albums. Add, edit and send them, use one as wallpaper, profile picture or for a contact. Deleted ones wait in the trash |
| Camera | Pictures of the city and selfies. Off until `camera` in `config.features.lua` is `true` |
| Clock | Alarms, timers and a stopwatch with laps |
| Calendar | A month, what is on each day, appointments that come again, reminders, notes from the notes app |
| Bank | The accounts of the player and what came and went, sending money, slips, a notification when somebody pays. It is only there while a bank runs |
| Bills | What is open, what is over, paying and saying yes or no to an invoice. A page of the bank app, and an app only where there is no bank |
| Weather | How warm it is, the next hours and days, and whether the power is out |
| Notes | Saved while typing, can be pinned |
| Calculator | Knows multiplication before addition, percent, and what was calculated before. Works with the keyboard |
| App store | Apps of other resources and the ones that were removed |
| Settings | Profile, look, wallpaper, time, sound, notifications of each app and of the work, do not disturb, passcode, size and side of the screen, erasing |

## Requirements

- raven_core 3.8.0 or newer
- [raven_lib](../../[core]/raven_lib/README.md) 1.10.0 or newer
- oxmysql

[raven_weather](../raven_weather/README.md) and [raven_logs](../raven_logs/README.md) are used when they run. They are not needed. Without raven_weather, or with its real weather switched off in its config, the weather app shows the weather of the game and no forecast. Another weather script goes into the hooks `Weather` and `Forecast`. Calls need pma-voice, without it a call connects but nobody hears anything.

Requests to the police are cases of [raven_police](../raven_police/README.md) 1.5.0, and those to the medics cases of [raven_ambulance](../raven_ambulance/README.md) 1.4.0 with its `dispatch` turned on. Without them the phone keeps the requests alone. Another script goes into `config/functions/config.cases.server.lua` and `config.cases.client.lua`.

The bank app is for raven_banking 1.2.0 or newer with its exports `getInfo`, `getAccounts`, `getHistory`, `getRecent`, `lookup` and `pay`, and its event `raven_banking:changed`. The phone cancels that event when it shows the money itself, so the player reads it once. Without a bank the app is nowhere on the phone. The bank moves the money and decides who may send how much and what it costs, the phone only asks. Another bank goes into `config/functions/config.bank.server.lua`, nothing else has to change. The cards with money in a chat need it too, and are not in the menu without it.

Envelopes and signs need the exports `makeEnvelope`, `openEnvelope`, `getEnvelope` and `getSign` of raven_banking 1.2.0. Repeating transfers and approvals need raven_banking 1.3.0 with `addSchedule`, `getSchedules`, `stopSchedule`, `getApprovals` and `answerApproval`. The phone has a switch for each in `config/config.features.lua`, and what the bank has switched off is not on the phone either. Repeating transfers and approvals are off in raven_banking until its owner turns them on. The bank keeps the money of an envelope and gives back what nobody took, the phone decides who is in the chat and may open it.

Bills need raven_billing with its exports `getBills`, `pay` and `accept` and its events `raven_billing:created`, `paid`, `cancelled` and `overdue`. The phone cancels an event when it tells the player itself. `getInfo`, `getSources`, `getBill` and `payFor` are used when they are there: without them everything is paid from the main account, and no bill can be sent to a chat. Another billing resource goes into `config/functions/config.billing.server.lua`.

## Install

1. Put the item into the database, it is at the end of `sql/raven_phone.sql`. The tables are made when the resource starts
2. Start it:

```
ensure raven_lib
ensure raven_phone
```

`F1` takes the phone out, or using the item. Players change the key in the key bindings of FiveM. `Config.NeedItem = false` gives everybody a phone without the item.

## Pictures from outside

| Step | What happens |
| --- | --- |
| Link | Has to be `https` and one of the sites in `config.pictures.lua`. The server loads it, does not follow it anywhere else, and looks at the first bytes to see that it is a picture |
| Copy | The game turns it into WebP: 2048 pixels on the longest side, quality 92, at most 2 MB, and a small one for lists. The quality only goes down when a file would be larger than that |
| Name | From then on the picture is a name of twelve letters and digits, like `k3f0x9a2m7qd`. That is all that is saved and sent, however long the link was |

- Where a picture is chosen the phone says which size fits:

| For | Width × height in pixels |
| --- | --- |
| Story, wallpaper | 1080 × 2340 |
| Post | 1080 × 1080, or upright 1080 × 1320 |
| Profile, contact, group | 1080 × 1080 |

- Other sizes work too. A story fills the screen with a picture more than one and a half times as high as it is wide, others are shown whole with a blurred edge. Of a GIF the first picture is kept
- A link that runs out later changes nothing, the copy is on the server
- The site a picture came from never sees who looks at it
- Where a photo was taken is not kept
- A player has 60 pictures and adds 20 an hour. Both are in the config, and so are the sizes
- `phonepicture remove <name>` takes a picture away from everybody who uses it

The files are in the folder `pictures` of this resource. Keep that folder when you update. To keep them somewhere else, use a store that speaks the S3 protocol. Write this into `server.cfg` above `ensure raven_phone`:

```
set raven_phone_store "https://store.example.com"
set raven_phone_store_bucket "phone"
set raven_phone_store_region "us-east-1"
set raven_phone_store_key "..."
set raven_phone_store_secret "..."
```

Use `set` and never `setr`, players can read what is written with `setr`. The bucket has to let everybody read, its address goes into `public` in `config.pictures.lua`, and it has to allow `GET` from every origin (CORS) or pictures can not be edited. The key needs the rights to save, read, delete and list: without the last one many stores do not say that a file is missing, and deleted pictures without a file stay in the queue until the trash empties. Pictures that are already on the server do not move there by themselves. Any other store goes into the three functions of `config/functions/config.storage.server.lua`.

Players reach the files through the port of the server. Behind a proxy set `url` in `config.pictures.lua`.

## Camera and photos

The camera is off after an update. `camera = true` in `config/config.features.lua` turns it on, and everything about it is in `config/config.camera.lua`.

Opening the app puts the phone away. The player looks through the camera with the whole screen, aims with the mouse and uses the keyboard. A frame in the middle shows what is on the picture. The phone comes back when they leave.

| Key | What it does |
| --- | --- |
| Mouse | Looks around. In a selfie the camera moves around the face |
| Wheel | Zoom from 0.5 to 10 |
| `Enter` or the left button | Takes a picture. Again stops the timer |
| `Up`, `Down` | Camera higher and lower, held |
| `Q`, `E` | Tilts the camera, held |
| `G` | Shape: 1:1, 4:3, 3:4, 16:9, 9:16 or the whole screen |
| `F` | Soft background, sharp is what the middle of the frame shows |
| `H`, `V`, `R`, `Z` | Flash, timer, filter, lines for the thirds |
| `C`, `Y` | Selfie, and the pose of a selfie |
| `Escape` | Back to the phone |

- Every key is in `keys` of `config.camera.lua`. `false` takes the button away together with what it does. A key is a place on the keyboard with its name on an English one, so it stays where it is on others
- Walking and talking work while the camera is open, everything else of the game is off. Keys that other resources register themselves still work, so choose others when two do something at once
- The picture is taken with the full height of the screen, also in a small frame, and saved in the size of `Config.Pictures`
- Only the game is on a picture, nothing that other resources draw as a page. What a resource draws into the game itself, like markers, is on it. Hide that in the hooks `CameraOn` and `CameraOff` of `config/functions/config.functions.client.lua`, or ask the export `isCameraOpen`
- The camera does not start while somebody swims, falls or while another resource shows a camera of its own, and it stops when they swim or fall
- A call, an alarm or an offer of somebody nearby brings the phone back with its home screen. The camera goes on when that is over, unless the player did something else on the phone or put it away
- Pictures of the camera count towards the 60 pictures and the 20 an hour like every other one
- A filter changes the picture itself. An edited picture is a new one, the old one stays
- Deleting takes a picture away from everybody: profile, contacts, messages, posts. It waits in the trash for the `trashDays` of `config.pictures.lua` and only the owner sees it there. Its address stops working at once, but whoever looked at it before can have it in the memory of their game for up to a day. When it comes back, messages and posts show it again
- Pictures in the trash do not count towards the 60. `phonepicture remove` deletes at once

## Messages and calls

- A message is saved in a queue that is written once a second, however many people write at the same time
- A player can write to a few new people an hour and not send the same text over and over. The numbers are in `config.messages.lua`
- Messages and calls are deleted after some days, at the time of `Config.CleanAt`
- Who blocks a number gets no calls and no messages from it. Hiding a number works for calls only
- A report goes to the hook `Reported` and to the log, with the text and the number that wrote it
- The staff can read chats and calls through a script such as raven_logs, which decides who may and writes down each reading. `staffRead` in `config.features.lua` closes that. With `staffKeep` a message that was taken back and a call that was taken out of the list are kept for the staff as long as the others
- A group that everybody left is deleted, for the staff too

Voice is in `config/functions/config.voice.server.lua` and `config.voice.client.lua`. Change them for another voice resource. A player who puts themselves into the channel of a call they are not part of is taken out and written to the log, see `Config.VoiceWatch`.

## Services

<p align="center"><img src="../../docs/media/ui/phone-services.webp" width="860" alt="Services on top of the contacts, the requests to the police, one of them, and calling back"></p>

A service is a number of a job. One line in `config.calls.lua` is all a job needs, with its name as `service_<name>` in `config.locale.lua`:

```lua
{ name = "taxi", number = "1200", jobs = { taxi = 0 }, duty = true },
```

- Calling rings at everybody on duty, writing makes a request. A player has one open request at a service: what they write or call later belongs to it
- People on duty find the requests in Messages. Before one of them takes a request they read it and see the area, the exact place comes with taking it. A case of raven_police or raven_ambulance shows the place on their own board, as far as the config there allows
- A new request that puts a card of raven_police on the screen of an officer makes no second notice on their phone. It is in Messages all the same
- When two take it at the same moment the server gives it to one, and the other reads who has it
- The caller reads answers in the name of the service. `names` in `config.requests.lua` shows them who writes
- With nobody on duty the caller is told so, and the request waits for whoever comes
- Who goes off duty, loses the job or has no phone sees no requests and gets none. What they had goes back to the others. In handcuffs the phone does not open, and what they had goes back within a minute. With a case the job script decides when that is
- A place is always the one the server knows of the player. With `locate = false` in `config.requests.lua` it is only there once the caller sends it, and a case of raven_police or raven_ambulance starts at that moment
- The services stand on top of the contacts and in the phone app, with a button to send the own location, to write and to call. `Config.ServiceStatus` lets them say whether anybody is on duty
- Whoever took a request calls the caller back from its chat or from the case, and for `after` minutes when it is finished. The caller sees the service, also when they missed the call. Hidden callers can be called back while their number stays hidden. `back` in `config.requests.lua` changes or turns off all of this
- Limits for open requests, new ones an hour and messages, and the days until they are deleted, are in `config.requests.lua`
- `requests` in `config.features.lua` turns writing off, `call` and `write` in the line of a service only for that one

### Work notifications

In Settings, for people with a job of a service. Every row can be off, or only without sound, vibration or banner. Turned off means quiet: the request is still in the list and the case on the board.

| Row | What it is for |
| --- | --- |
| `call`, `new` | A call to the service, a new request |
| `mine`, `others` | A new message in a request the player took, or somebody else did. The second one is off on a new phone |
| `case:<kind>` | The cards of raven_police, one row for each kind. The switch in its window is the same one |
| `down`, `queue` | Somebody calls the medics, and the question of the queue of raven_ambulance. A medic who turned the question off is skipped |

`Config.Work` in `config.requests.lua` has the rows that start turned off, the ones nobody can turn off, and how long the break lasts. `workNotices` in `config.features.lua` takes the page away.

## World chat

- A post has the name and the picture of the profile, never the phone number. When somebody changes them their old posts change too
- One post every 10 seconds and 20 an hour, 90 answers an hour, and not the same text over and over. All of it is in `config.feed.lua`
- A repost brings a post to the top for everybody, at most every 30 minutes
- Who hides or blocks somebody does not see their posts and hears nothing of their answers and likes
- The writer hears of answers and reposts at once, and of likes together. Readers see how many posts are new, and load them when they want to
- Following somebody puts their posts in a list of its own, and they hear of it once. A page shows posts, followers, who they follow and all likes, and the lists open from there. Hiding ends following, blocking ends it for both
- Players in a group of `Config.Feed.staff` can delete every post on their phone. `phonepost remove <number>` does it from the console, the number is in the log of the report
- A report goes to the hook `PostReported` and to the log. `Config.Hooks.WillPost` can refuse a post, for example for words nobody may use
- Posts nobody brought up for 30 days are deleted at the time of `Config.CleanAt`
- `feedPictures`, `feedReplies`, `feedLikes`, `feedReposts`, `feedFollow` and `feedReport` in `config.features.lua` turn parts off, `enable = false` at `feed` in `config.apps.lua` turns all of it off

### Who sees what

| For | Who sees the post or story |
| --- | --- |
| Everybody | The whole city. With a private account it is for followers |
| Followers | Who follows the writer |
| Close friends | Who the writer put on the list, out of the followers. Nobody is told when they are put on it, a star is on what was written for them |

- Whoever wants to follow a private account asks for it, and the owner lets them or not. Until then they see the name, the picture and the numbers, no posts and no stories
- Turning the account back lets everybody in who asked
- The server checks it for every post, answer, like and story. Something for followers or close friends can not be reposted
- `feedPrivate`, `feedAudience` and `feedClose` turn these off

### Stories

- A picture or a colour with words, a song, or all of it. The words can be dragged up and down
- Tap right for the next one, left for the one before, hold to stop, pull down to close
- The writer sees who looked at it and who gave it a heart
- They are gone after `Config.Stories.hours`. Lengths and limits are in `config.stories.lua`, `stories`, `storyHearts`, `storySeen` and `storySongs` turn parts off
- `Config.Hooks.WillStory` can refuse one. Reports go to `PostReported` with `story = true`, and `phonepost remove <number>` deletes stories too

The newest posts are asked for once for everybody who opens the app at the same moment, and new ones are told only to phones that show the list, together every five seconds.

## Music

A link of YouTube works at once. Searching by name needs a key of your own for the YouTube Data API v3, in `server.cfg`:

```
set raven_phone_youtube "the key"
```

Use `set`, not `setr`, so no player can read it. Google gives 100 searches a day to a project, several keys of one project share them, and more can be asked for there. Every song that was found is kept in the database for the whole city, so most searches need no call at all. Without a key players find songs others brought in, and paste links for new ones.

- Songs are played by the player of YouTube inside the page. Nothing is downloaded and nothing goes through the server of the game
- The game of every player loads songs and covers from YouTube itself, so YouTube sees their address like on any website
- Only the player hears the music. With the speaker on people within `Config.Music.speaker.range` hear it too, quieter with every step away. `musicSpeaker = false` takes the speaker away
- It is quiet during a call and while a story with a song is on the screen
- `playlists`, `musicAway`, `musicSearch` and `storySongs` turn parts off, `enable = false` at `music` in `config.apps.lua` takes the app away
- Some clips can not be played outside of YouTube. They are skipped, and the player reads why

The rules of YouTube want its player to be seen, at least 200 by 200 pixels large, and no music without the picture. The phone shows the cover instead of the video and goes on while it is put away, which is not what these rules say. Decide for your server whether you want that. Turn off the app and `storySongs` if you do not, or set `player`, `cover` and `large` in `config.music.lua` to a source of your own that speaks the same language.

## Sounds around a phone

| What | Where |
| --- | --- |
| People nearby hear a phone at all | `Config.Around.enable` |
| What they hear: calls, alarms, messages | `Config.Around.calls`, `alarms`, `notices`. Only calls are on |
| How far and how loud | `Config.Around.range`, `volume` |
| Speaker in a call | `Config.Calls.speaker` |
| Music on the speaker | `musicSpeaker` in `config.features.lua`, `Config.Music.speaker` |
| Vibrating, and the trembling of the phone on the screen | `Config.Vibrate` |

The ringtone gets quieter with the distance, is gone at the edge of the range, and stops when the call is answered, turned down or over. Players can turn it off for their own phone in Settings. The server checks who is near and what is ringing, a player can not make a noise without a call.

## Appointments

- One made in a chat is a message there, everybody in the chat is reminded. Who made it changes it, in a group the admins too
- Reminders come for players who are in the game. Muted chats and do not disturb count for them as well
- One that comes again keeps its hour in the time zone it was made in. The 31st is the last day of a shorter month

## Shops of players

Off until `shops` in `config/config.features.lua` is `true`. In the bank app, under the number of an account, a player gives the shop a name, chooses the account the money goes to, a fixed price or an amount the customer types, and how long it stays. The phone goes away, a dot follows what the player looks at, and a click pins it there. The same page moves it, changes it or takes it away.

Nobody sees anything of it in the city until they scan. Then the shops within 25 metres are small dots, and the ones within 3 metres are on the phone. Before paying, the customer sees the real name of the owner of the account next to the name of the shop.

One shop for each character and 24 hours at most is how it comes. `config/config.shops.lua` changes that for everybody, a job or a group, and has the distances, places where nobody can pin, and the look of the dots. A shop takes money until its time is up, also while its owner is away or not in the game, and it is still there after a restart. The server checks the place, the account, the price and the time with every payment. Where the sign of a real shop can be paid, no shop of a player can be pinned or paid.

`phoneshop remove` takes away the shop a member of the staff stands at. Who pinned, changed and removed what is in the log. `WillPinShop` in `config/functions/config.functions.server.lua` can refuse one, `ShopPinned`, `ShopGone` and `ShopPaid` tell what happened. `ShopPaid` gets the number of the payment, a script that hands something out for it writes that down. A shop whose account the bank does not know any more ends by itself. Shops need a bank that takes transfers to the number of an account. The client export `openApp("bank", "shops")` opens the page.

## Bills

The page shows what the player has to pay, the most urgent part in red, and below it what is over. A bill opens as a paper with every reason and its amount. From there it is paid, all of it or a part, from cash, the main account or another account. Which of them a phone may use is `Config.Billing.from` in `config/config.billing.lua`, and raven_billing decides whether this player may take money from it. When raven_billing leaves players no choice there, the phone shows none and the money is taken in the order of raven_billing. An invoice that asks first can be taken or refused. A bill the bank still works on stays in the list without a button to pay.

`billingChat` in `config/config.features.lua` is off until it is turned on. Then a bill can be sent to one person or a group, and anybody in that chat can pay it or a part of it. When somebody pays with their phone, the card changes for everybody in the chat and shows their names. A bill that is paid somewhere else shows on the card the next time the chat is opened. An answer that got lost can be asked for again for ten minutes without paying twice. raven_billing remembers whose money it was and gives it back to them when the bill is cancelled.

Nothing of it is on the phone while raven_billing does not run. It comes back by itself when that starts.

## Add an app

An app of rows needs no web page. The phone asks for a page, your script answers, the phone draws it:

```lua
exports.raven_phone:addApp({
    id = "taxi",
    label = "Taxi",
    about = "A ride to where you are.",
    category = "city",
    color = { "#ffc93c", "#c77d00" },
    page = function(playerId, name, data)
        return { title = "Taxi", rows = {
            { title = "Airport", text = "4.1 km", value = "$420", action = "ride", data = 3, confirm = "A ride to the airport?" },
            { title = "Your rides", page = "past" },
        } }
    end,
    action = function(playerId, name, data, input)
        return { say = "A driver is on the way" }
    end,
})
```

With `ui = "html/phone.html"` instead of `page` the app is a web page of your resource. Two lines in its head give it the look of the phone and `Phone`, see the top of `html/addon.js`:

```html
<link rel="stylesheet" href="https://cfx-nui-raven_phone/html/addon.css" />
<script src="https://cfx-nui-raven_phone/html/addon.js"></script>
```

`example/raven_phone_example` has one of each. Copy the folder next to raven_phone to try it.

| Field | Meaning |
| --- | --- |
| `id` | 1 to 32 of `a-z`, `0-9`, `_`, `-` |
| `label`, `about`, `by` | Name, description and maker in the store |
| `category` | A shelf of `Config.Categories` |
| `icon` | One SVG path in a 24 by 24 box, drawn as a line |
| `picture` | `nui://` address of a picture instead of the icon |
| `color` | One colour or two, from top to bottom |
| `jobs` | `{ police = 0 }`: only these jobs from that grade up |
| `preinstalled` | `true` puts it on every phone, the player can remove it |
| `ui` | An html file of your resource. List it under `files` in your fxmanifest |
| `page`, `action` | Functions of an app of rows |

A row: `title`, `text`, `value`, `tone` (`good`, `bad`, `warn`, `quiet`), `picture`, `head = true` for a heading, `page` to open a page, `action` to run something, `data` that comes back with it, `ask = { label, number, most }` to ask for a text or number first, `confirm` for a question first.

An answer of `action`: `say` for a short message, `tone`, `back = true` to go back a page, or a whole page with `rows`.

The phone checks the job before it calls `page` or `action`. `data` and `input` come from the player, check them like any other event. Add the app again in `onResourceStart` when raven_phone restarts, the sample does.

From a client script `addApp` is the same without `playerId` in the functions.

## Exports

### Server

| Export | What it does |
| --- | --- |
| `notify(target, notice)` | `target` is a player id, a list, a phone number as text or `-1`. `notice` has `app`, `title`, `text`, `sound = false`, `page` and `data` for what opens on a click |
| `setBadge(playerId, app, count)` | The number on an icon, 0 takes it away |
| `getNumber(target)` | The number of a player id or an identifier |
| `getPlayer(number)` | Player id and identifier behind a number. The id is `false` when they are not in the game, `nil` alone when nobody has the number |
| `setNumber(target, number)` | Gives a number. `false, "taken"` when somebody has it |
| `formatNumber(number)` | The number as it is shown |
| `message(target, { from, text })` | A message from a name like "City hall". `target` is a player id, a phone number or an identifier, they read it later when they are not here. `coords` or `picture` instead of `text` sends a place or a picture |
| `call(playerId, number, { hidden })` | Lets a player call a number. Gives the id of the call, or `false` and why |
| `callBack(playerId, id, { hidden })` | Lets a player call back who a request came from, when they took it. Gives the same as `call` |
| `endCall(playerId)`, `isInCall(playerId)` | |
| `hasPhone(playerId)`, `isOpen(playerId)`, `close(playerId)` | |
| `addApp(app)`, `removeApp(id)` | |
| `refreshApp(playerId, id, page)` | Loads a page again when the player looks at it |
| `removePicture(name, by)` | Takes a picture away from everybody |
| `removePost(id, by)` | Deletes a post of the world chat and what is below it, or a story |
| `addShop(playerId, { coords, name, account, price, hours })` | Pins a shop for a player with every rule of the phone. Without `price` the customer types it. Gives the id, or `false` and why |
| `getShops(playerId)` | The shops there are now, of one player or of all: `id`, `uid`, `account`, `name`, `price`, `coords`, `till` |
| `removeShop(id, by)` | Takes a shop away |
| `getTalk(identifier)` | For the staff, also while the player is away: `{ number, calls, seconds, people }`, the people they talk to most first, each with `number`, `name`, `identifier`, `messages`, `calls`, `seconds` and `last`. Without an answer it gives `nil` and why, like the three below: `"no_phone"`, `"off"` with `staffRead` turned off, or `"not_ready"` while the script starts |
| `canStaffRead()` | Whether `staffRead` lets scripts of the staff use the four around this line |
| `getCalls(identifier, { before, count })` | Their calls, the newest first: `id`, `at`, `state` (`out`, `in` or `missed`), `number`, `name`, `identifier`, `seconds`, `hidden` and `removed` |
| `getChats(identifier)` | Their chats, the last used first: `id`, `kind` (`pair`, `group` or `service`), `name`, `number`, `identifier`, `people`, `messages`, `last` |
| `readChat(identifier, chat, { before, count })` | The messages of one of those chats and who is in it. Check who asks before you show it to somebody, and write it down |
| `sendBill(playerId, bill, chat)` | Sends a bill of a player to a chat, by the number of the chat or the phone number of somebody, with every rule of the phone |
| `getRequests(service)` | The open requests to one service or to all, the oldest first: `id`, `service`, `state` (`waiting` or `taken`), `playerId`, `name`, `number`, `coords`, `taker` and `at` |
| `openRequest(playerId, service, text)` | Writes to a service for a player with every rule of the phone. `false` and why when it was not sent |
| `takeRequest(playerId, id)`, `giveBackRequest(playerId, id)` | As if somebody on duty had done it on their phone. `false` and why when it did not work |
| `closeRequest(id)` | Ends a request, whoever took it. A case of a job script stays open |
| `getWork(playerId, keys)` | What a player turned off in their work notifications: `{ [key] = { bits, quiet } }`. `bits` is 1 for all of it, 2 the sound, 4 the vibration and 8 the banner, `quiet` the `os.time` until when everything is off |

The server event `raven_phone:serviceCalled` has `(playerId, service, call)` when somebody calls a service of `Config.Services`, with `call = { number, hidden, rings, request, located }`. `number` is the one of the caller, `hidden` says that they do not want to show it, `rings` is at how many phones it rings, 0 when nobody is there, and `request` is the number of the request it belongs to, `nil` without one. When `located` is `false` the caller did not give their place: do not take it from the player.

`raven_phone:requestOpened`, `requestTaken`, `requestBack` and `requestClosed` tell what happens to a request, with what `getRequests` answers for one and, for `requestTaken` and `requestClosed`, the player id of who did it. `raven_phone:workChanged` has the player id of somebody who changed their work notifications.

### Client

| Export | What it does |
| --- | --- |
| `open()`, `close()`, `isOpen()` | |
| `openApp(id, page, data)` | Takes the phone out and opens the app |
| `canCallBack()` | Whether the player has a phone that can call back who a case came from |
| `callBack(service, case)` | Takes the phone out and calls them. `service` is a name in `Config.Services`, `case` the number a job script gave the case. The server only does it for somebody who goes there |
| `isCameraOpen()` | Whether the camera of the phone shows the game now |
| `notify(notice)`, `setBadge(id, count)` | |
| `sendApp(id, data)` | To `Phone.on("data")` of the web page of an app |
| `getWork(key)` | What the player turned off for a row of the work notifications, as `now, chosen`. `chosen` is without the break. The bits are the ones of the server, `nil` as long as it is not known |
| `setWork(keys, bits)` | Sets the same for one or more rows. `false` when the config keeps one of them on |
| `choseWork(prefix)` | Whether the player ever set a row that starts like this, such as `case:` |
| `buzzWork(key)` | The phone vibrates for something a job script shows by itself, when its owner wants that for the row |
| `block(on)` | Keeps the phone away, for a cutscene. Every resource lifts only its own |
| `addApp(app)`, `removeApp(id)` | |

## Commands

| Command | Who |
| --- | --- |
| `phoneshop remove [number]` | Console and `command.phoneshop`. Without a number the shop the player stands at |
| `phonepost remove <number>` | Console and `command.phonepost` |
| `phonepicture remove <name>` | Console and `command.phonepicture` |
| `phonenumber <player id> <number>` | Console and `command.phonenumber` |

## Config

| File | What is in it |
| --- | --- |
| `config/config.general.lua` | Key, when it can be used, number, defaults of a new phone, limits, passcode, notifications, logs |
| `config/config.features.lua` | What a phone can do, one switch each |
| `config/config.motion.lua` | How long everything on the screen moves, and whether it does |
| `config/config.models.lua` | Items, props, colours, animations, light |
| `config/config.apps.lua` | Apps, dock, shelves, limits of the store |
| `config/config.messages.lua` | Lengths, groups, colours of chats, limits, how long messages are kept |
| `config/config.calls.lua` | Ringing, people in a call, speaker, services, how long calls are kept |
| `config/config.requests.lua` | Writing to services: limits, what the people there see, how long it is kept, and the work notifications |
| `config/config.plans.lua` | How many appointments, reminders to choose from, how long old ones are kept |
| `config/config.bank.lua` | Rows that load at once, which money shows a notification, wrong numbers |
| `config/config.share.lua` | How near somebody has to be, how long an offer and a code last, how many somebody can hand out, requests for money in chats, wishes and looks of envelopes |
| `config/config.billing.lua` | Bills: what they can be paid from, which chats they can go to, notifications |
| `config/config.shops.lua` | Shops of players: how many, how long, distances, places where nobody can pin, dots, keys |
| `config/config.feed.lua` | Length and pictures of a post, how often somebody can write, like and report, who can delete, how long posts are kept |
| `config/config.stories.lua` | How long stories stay, how many, their length and colours |
| `config/config.music.lua` | Searches a day, playlists, how far the speaker is heard, where songs and covers come from |
| `config/config.pictures.lua` | Ways to add a picture, sites, sizes, limits, albums, days in the trash |
| `config/config.camera.lua` | Zoom, shapes, timers, flash, looks, poses, where the camera is |
| `config/config.sounds.lua` | Ring tones and notification sounds, written as notes, vibrating, what people nearby hear, alarms, do not disturb |
| `config/config.weather.lua` | What each weather looks like and how warm it is |
| `config/config.locale.lua` | All texts |
| `config/config.database.lua`, `config/config.database.talk.lua`, `config/config.database.staff.lua`, `config/config.database.plans.lua`, `config/config.database.bills.lua`, `config/config.database.feed.lua`, `config/config.database.stories.lua`, `config/config.database.music.lua`, `config/config.database.shops.lua`, `config/config.database.billing.lua`, `config/config.database.pictures.lua`, `config/config.database.requests.lua` | Tables and queries |
| `config/functions` | Framework, voice, bank, bills, cases of services, hooks and where pictures are stored |

The style of the page can be changed in `html/custom.css`, without building.

## Build the page

`html/` is ready to use. To change the page:

```
cd web
npm ci
npm run dev
npm run build
```

`npm run dev` is a phone in the browser with made up data. `?theme=light`, `?weather=RAIN`, `?minute=720`, `?finish=steel`, `?addons`, `?code=1234`, `?noreal` (no forecast), `?silent`, `?still`, `?off=quiet,groups` (features turned off), `?nokey` (no search for music), `?real` (plays real songs), `?second` (payments wait for a second person) `?around` (two shops next to the player), `?own=1` (a shop is pinned already), `?nobills` (no raven_billing), `?oldbills` (a raven_billing without the newer exports), `?paid` and `?many` (no open bills, or a lot of them), `?duewaits` (a bank that is still working on the payment), `?duty=police` (on duty at a service), `?locks=new,call` (work notifications that stay on), `?nobody` (nobody on duty) and `?empty` change what it shows.

## Tests

```
node tools/unit/run.js "[raven]/raven_phone/tests/domain_test.lua" "[raven]/raven_phone/tests/server_test.lua" "[raven]/raven_phone/tests/around_test.lua" "[raven]/raven_phone/tests/song_test.lua" "[raven]/raven_phone/tests/shops_test.lua" "[raven]/raven_phone/tests/billing_test.lua" "[raven]/raven_phone/tests/work_test.lua"
node --test "[[]raven]/raven_phone/web/tests/*.test.mjs"
```
