# Changelog

All notable changes to raven_phone. Versions follow [semantic versioning](https://semver.org).

## [1.11.1] - 2026-12-30

### Fixed
- Leaving the character closes the phone and forgets what belongs to it. The game never told the phone, so everything stayed until the next character was there
- With `Compat.ItemNetEvents` of raven_core the phone notices that the last phone left the bag

## [1.11.0] - 2026-12-30

In a config you already changed:
- Add `requests` and `workNotices` to `config/config.features.lua`, and `desk` to `Config.Rates` in `config/config.general.lua`
- `config/config.requests.lua`, `config/config.database.requests.lua`, `config/functions/config.cases.server.lua` and `config/functions/config.cases.client.lua` are new
- Copy `Config.FrameworkWorks` and `Config.FrameworkHasJobs` into your `config/functions/config.framework.server.lua`, and the hooks `WillRequest`, `Requested`, `WillTakeRequest`, `RequestTaken` and `RequestClosed` into your `config/functions/config.functions.server.lua`
- Add `serverSetJob` and `serverSetDuty` to `config/config.events.lua`
- Add `Config.ServiceStatus` to `config/config.calls.lua` when the list of services should not say whether anybody is on duty
- Copy the new texts of `config/config.locale.lua`: `desk_`, `work_`, `event_desk` and `service_`

### Added
- Writing to the services of the city, such as the police, the medics, the mechanics and the council: text, pictures and the own location in one chat, from the list of services or by typing the number in Messages. The chat says when it was sent, who took it, and when it is over
- A box in Messages for the people on duty in a service. Everybody there sees the same request, one of them takes it, and only that one gets the way. They answer in the name of the service, give it back or finish it
- A call to a service makes a request too. Calling and writing are one request and one case
- The services are on top of the contacts, for everybody and without saving them. Each row calls, writes or sends the own location with one press, and says whether anybody is on duty there, never how many. `Config.ServiceStatus` in `config/config.calls.lua` turns that off
- Whoever took a request calls back from its chat, from their case in raven_police or raven_ambulance, and for ten minutes after it is finished. The other side sees the service and not the number of who calls. Somebody who called with a hidden number can be called back too, and the number stays hidden. All of it is in `back` in `config/config.requests.lua`
- raven_police 1.5.0 and raven_ambulance 1.4.0 have the same case: whoever takes it on the phone has it there, and the other way round. An officer who gets a card for a new case gets no second notice on the phone. Without them the phone does it alone
- Settings has a page for work notifications: calls, new requests, messages, the kinds of cases of the police and the calls of the medics, each with its own switch for sound, vibration and banner, and a button that keeps all of it quiet for a while. Kept for each character
- The service `council`. A service whose jobs the server does not have is not in the phone, and any other job needs one line in `config/config.calls.lua`
- Exports `getRequests`, `openRequest`, `takeRequest`, `giveBackRequest`, `closeRequest`, `callBack` and `getWork` on the server, `getWork`, `setWork`, `choseWork`, `buzzWork`, `canCallBack` and `callBack` on the client, and events for requests that are opened, taken, given back and closed
- The tables `raven_phone_requests`, `raven_phone_request_writers` and `raven_phone_work` are made on start

### Changed
- `raven_phone:serviceCalled` has `request` in its third value, the number of the request the call belongs to, and `located`, which is `false` when `locate` in `config/config.requests.lua` is off. A script then waits for the place instead of taking the one of the player
- `WillCall` has a third value, the name of the service somebody calls back for
- The services in the phone app are the same list as the one in the contacts, and a missed call from a service goes back to the service

## [1.10.1] - 2026-12-29

### Changed
- The camera takes [raven_hud](../raven_hud/README.md) off the screen while it runs. In a config you already changed, copy `Config.Hooks.CameraOn` and `Config.Hooks.CameraOff` from the new `config.functions.client.lua`

## [1.10.0] - 2026-12-29

### Changed
- What the phone draws on the game itself has the look of the other scripts and lets the game show through: the keys and the shapes of the camera, and the bar for the place of a shop
- The bars for the room of the pictures and the time of a story are plain with round ends, sliders follow the accent of `custom.css`
- Nothing changes in the config, the exports or the messages to the page

## [1.9.2] - 2026-12-27

### Changed
- The examples in the config use the item names of `examples.sql` in raven_core, all of them are in [Item names](../../%5Bcore%5D/raven_core/docs/item-names.md), `tool_phone` for `phone_pro_max`. Keep your own config when your server has the old names, or rename the items yourself. `sql/raven_phone.sql` adds the new one

## [1.9.1] - 2026-12-27

### Changed

- Every function in `config/functions` says above it which values it gets, what they are, and what it has to give back. Nothing works differently, so files you changed can stay as they are

## [1.9.0] - 2026-12-27

In a config you already changed:
- Add `staffRead` and `staffKeep` to `config/config.features.lua`
- Take `Config.DatabaseCalls` and `Config.DatabaseWipeTalk` from the new `config/config.database.talk.lua`. With the old ones a call that was taken out of the list still takes one of the places in it
- `config/config.database.staff.lua` is new

### Added
- Exports `getTalk`, `getCalls`, `getChats` and `readChat` for scripts of the staff: who a player talks to most, their calls, their chats and what is in them. raven_logs 1.22.0 shows them on the page of a player to the people its config allows. `staffRead = false` closes all four, `canStaffRead` says so
- A message that was taken back and a call that was taken out of the list stay readable for the staff until they are as old as everything else that is deleted. On the phones they are gone as before. `staffKeep = false` deletes them at once. The table `raven_phone_unsent` is made on start

## [1.8.0] - 2026-12-26

### Added
- Server event `raven_phone:serviceCalled` when somebody calls a service such as 191, also when nobody is there to answer. raven_police makes a case of it

## [1.7.1] - 2026-12-25

### Fixed
- A call, an alarm or an offer of somebody nearby during the camera shows the home screen of the phone and not an empty black one. The camera still comes back when that is over, unless the player did something else on the phone or put it away

## [1.7.0] - 2026-12-25

### Added
- A camera app: the phone goes away and the player takes pictures with the whole screen, aimed with the mouse and used with the keyboard. Selfies, zoom from 0.5 to 10, six shapes, higher and lower, tilt, a soft background, a timer, a flash, filters and lines for the thirds. Every key can be changed or taken away. The camera is on the lock screen too
- Poses for selfies that everybody around sees
- Photos: favourites, albums, choosing several pictures at once, how much space they take, and swiping from one to the next
- Editing a picture: cutting, turning, straightening, mirroring, light, contrast, colour, warmth and looks. It is saved as a new picture
- A picture goes from the photos app into a chat, a post or a story, and can be the picture of a contact
- A trash: a deleted picture can come back for 7 days, and its old address stops working
- Pictures can be kept in a store that speaks the S3 protocol, set up in `server.cfg`
- `config/config.camera.lua`, and the switches `camera`, off until it is turned on, `albums`, `edit` and `trash`
- Listening in on a call of others reaches the anti-cheat of raven_core 3.11.0 or newer as `phone`. It is only logged. In a config you already changed, copy `Config.FrameworkFlag` from the new `config.framework.server.lua`, without it the console has a line as before
- The bank app knows payments of bills in the history, and leaves out accounts that are only there to pay bills from
- Client export `isCameraOpen` and the hooks `CameraOn` and `CameraOff`, to hide what is drawn over the game
- Tables `raven_phone_albums`, `raven_phone_album_media`, `raven_phone_trash` and `raven_phone_leftovers`, they are made when the resource starts

### Changed
- Deleting a picture puts it into the trash. `trash = false` in `config.features.lua` deletes it at once, as before

## [1.6.0] - 2026-12-25

### Added
- Bills of agencies, jobs and other scripts in the phone: what is open, from whom, why, and how long until it is taken, and the ones that are over. A new bill and a cancelled one are notifications
- Paying a bill by phone, all of it or a part, or everything at once, from the accounts the config and raven_billing allow. Yes or no to an invoice that asks first
- A bill in a chat with one person or a group, so somebody else can pay it. The card shows who paid, and money of a cancelled bill goes back to them
- Bills are a page of the bank app, and an app of their own where there is no bank. Without raven_billing they are nowhere on the phone
- Switches `billing`, `billingPay`, `billingPart`, `billingAll`, `billingAnswer`, `billingHistory` and `billingChat`, which is off until it is turned on, and `config/config.billing.lua`
- `config/functions/config.billing.server.lua` for bills of another resource
- Export `sendBill`
- Table `raven_phone_bill_payers`, it is made when the resource starts

## [1.5.0] - 2026-12-24

### Added
- Shops of players: the code of an account, pinned to a place for 1, 3, 6, 12 or 24 hours, with a name and a fixed price or an amount the customer types. The owner chooses the place by looking at it, and can move, change or remove the shop at any time
- Small dots show the shops nearby while somebody scans, and are gone when the page closes. Next to one the shop is on the phone and can be paid, with the real name of the owner of the account shown first
- Switch `shops`, off until it is turned on, and `config/config.shops.lua` with how many and how long for everybody, a job or a group, distances, closed places, dots and keys
- Exports `addShop`, `getShops` and `removeShop`, the command `phoneshop remove`, the hooks `WillPinShop`, `ShopPinned`, `ShopGone` and `ShopPaid`, and lines in the log
- Table `raven_phone_shops`, it is made when the resource starts

### Changed
- The scan page lists everything that is near instead of the first four

## [1.4.0] - 2026-12-24

### Added
- Envelopes with money in a chat, for one person or for several of a group. The money is split evenly or at random, with a wish and one of four looks. Everybody in the chat sees how many are left, and who got how much when it is empty
- The sign of a shop is scanned in the bank app and paid there, with the amount of the sign when it has one
- A transfer can repeat every day, week or month, with or without an end. They are listed in the bank app and ended there
- What waits for a second person is in the bank app, with yes, no and taking it back
- Switches `envelopes`, `signs`, `schedules` and `approvals`. What raven_banking has switched off has no button on the phone
- Wishes and looks of envelopes in `Config.Envelopes` in `config.share.lua`

### Changed
- Pages change without a jump: what loads has the size of what comes, only shows when it takes long enough to see, and fades. A slip covers the page it came from
- Envelopes and signs need raven_banking 1.2.0, repeating transfers and approvals 1.3.0. Without them the bank app works as before

## [1.3.0] - 2026-12-24

### Added
- World chat: posts everybody in the city reads, under the name and picture of the profile and without an account. Up to four pictures, answers, likes and reposts
- New posts are counted at the top and load when the player wants them. Answers, likes and reposts of the own posts are notifications
- Following people: a list with only their posts, a notification for the one who is followed, and follow back
- A page for each person with their posts, how many followers and likes they have, and who follows whom, and hiding somebody without them knowing
- The size that fits, width and height, is told where a picture is chosen: stories, posts, profiles and wallpapers. Pictures show their own size
- Private accounts: who wants to follow asks first, and nobody else sees the posts and stories
- A post or a story is for everybody, for followers or for close friends
- Stories with a picture or a colour, words and a song. They are gone after 24 hours, the writer sees who looked and who liked them
- Music app: songs by name or by a link of YouTube, playlists, shuffle, repeat and what plays next. It goes on while the phone is put away and is on the lock screen, in the control centre and at the top of the phone
- A loudspeaker for music, people nearby hear it quieter with the distance
- Limits for posts, answers, likes and reports, in `config.feed.lua`, for stories in `config.stories.lua` and for music in `config.music.lua`
- Reports go to the hook `PostReported` and to the log. Groups in `Config.Feed.staff` delete posts on their phone, `phonepost remove` and the export `removePost` do it from outside
- Hooks `WillPost`, `Posted`, `WillStory` and `StoryPosted`
- Switches `feedPictures`, `feedReplies`, `feedLikes`, `feedReposts`, `feedFollow`, `feedReport`, `feedPrivate`, `feedAudience`, `feedClose`, `stories`, `storyHearts`, `storySeen`, `storySongs`, `playlists`, `musicSpeaker`, `musicAway` and `musicSearch`
- Tables for all of it, they are made when the resource starts

### Changed
- The bank app is for raven_banking 1.2.0. The bank decides who reads a history, the number on a slip is the one in the history, and money that came in is told once, by the phone or by the bank
- A payment that needs a second person, which raven_banking 1.3.0 can ask for, says that it waits and is not sent twice
- A bank that takes no orders from a phone shows accounts and their history only

### Fixed
- Money between two own accounts is no notification any more
- Only somebody who still sees a post is told about an answer to it
- Songs that are added to a playlist or a story by a link count for the searches of a day
- When the bank does not answer in time it is asked once more for the same payment, and a request that was paid from another account shows as paid
- Who joins a group or empties a chat no longer gets the requests for money of before
- What a player wrote can not look like a line of its own in the logs

## [1.2.0] - 2026-12-24

### Added
- Bank app: every account the bank lets the player use by phone, with its balance and history, money for a phone number, a contact or the number of an account, what it costs before it is sent, and a slip for everything that came or went
- Money leaves with a slide to the end. A payment that is sent twice counts once
- A notification when somebody sends money, `Config.Bank.notify`
- Balances can be hidden, and stay hidden until the player shows them again
- Send money from a contact
- Share a contact or the number of an account with people nearby. They are asked first, and a setting turns it off
- A code on the screen others nearby scan, for a contact or an account, with an amount if there is one
- Money in chats: send it to somebody in the chat, ask one person or a group for it, split a sum, and share the number of an account. A request shows who paid, and can be refused or taken back
- Switches `near`, `codes`, `shareAccount`, `chatMoney`, `bills` and `split` in `config.features.lua`, and distances and limits in `config.share.lua`
- Tables `raven_phone_bills` and `raven_phone_bill_people`
- The bank app comes and goes with the bank resource. `config/functions/config.bank.server.lua` is the place for another bank

### Fixed
- The letter on a profile without a picture is the first consonant in Thai, not the vowel in front of it

## [1.1.0] - 2026-12-24

### Added
- Messages: chats with one person and groups with admins. Text, pictures, places, contact cards, replies, six reactions, forwarding, search, pin, mute, block and report
- Nicknames and seven colours for a chat, seen by everybody in it. Both of two people set them, in a group the admins
- Pinned messages at the top of a chat, seen by everybody in it
- A chat can be muted for an hour, eight hours, a week or until it is turned on again
- Calendar with appointments for one player or a chat: repeat, reminder, and a note that can come from the notes app. In a chat it is a card that opens it
- Do not disturb for an hour, until seven in the morning or by a plan with days of the week. Settings for who still rings, a second call within three minutes, and apps that still notify
- Each app has its own switches: notifications, sound, banner, and the text on them
- The real weather with the next 24 hours and seven days, when raven_weather 1.6.0 follows a real place
- Sent, delivered and read, and who is typing
- Phone: calls with a list, a keypad and services. A second call, hold, merge, mute and a hidden number
- A limit for new people one player puts into groups within an hour, `Config.Messages.invites`
- A muted player's game sends the others of the call no voice at all
- Speaker in a call. People next to the phone hear the others, quieter with the distance
- People nearby hear the ringtone, quieter with every step away, until the call is answered or over. Each kind of sound has its own switch in the config
- A silent phone vibrates and is heard by nobody else. Vibrating always, when silent or never is in the settings
- `config.features.lua`: one switch for each feature. What is off is not shown and the server refuses it
- `config.motion.lua`: the length and curve of every movement, or none at all. Players can turn movements off
- An incoming call opens at the top of the phone while somebody uses it, fills the screen when it is locked, and shows at the edge of the screen while the phone is put away. A call that was made small stays at the top of the phone
- Ringtone, hidden number and blocked people in the settings
- Exports `message`, `call`, `endCall` and `isInCall`, and hooks for messages and calls

### Changed
- The weather app goes by the time of the player
- The dock starts with Phone, Messages, Contacts and Photos

## [1.0.0] - 2026-12-23

### Added
- The phone as an item, with lock screen, home screen, control centre, notifications, search and a passcode the server checks
- A number for every character, kept when the phone is lost
- Eight apps: contacts, photos, clock, weather, notes, calculator, app store and settings
- Pictures from outside the game by link, from the clipboard or from a file. The server keeps its own copy under a name of twelve letters, so the length of a link does not matter and a link that runs out takes nothing with it
- Pictures as wallpaper, on the profile others see and for contacts
- The time where the player lives and the time in the city, next to each other. Alarms for both, they ring while the phone is put away
- `addApp`: other resources add apps that show up in the app store, made of rows or with a web page of their own. A sample is in `example`
- Notifications, badges and numbers for other scripts through exports
