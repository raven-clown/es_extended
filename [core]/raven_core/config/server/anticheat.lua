--@ Server-only file, players never see these values
--@ Every check runs on the server from the state the game syncs, nothing relies on client scripts
--@ Everything starts as 'log'. Watch the logs for a while before switching anything to 'kick'
Config.AntiCheat = {
    Enabled = true,

    --@ What to do on detection, 'log' | 'kick' | 'ban', used by every check not listed in Actions
    --@ 'ban' hands the player to BanResource. When that resource is not started or refuses, the player is kicked and the console says why
    Action = 'log',
    --@ Per check override. Check names: teleport speed fly invisible godmode armour health weapon ammo
    --@ superjump noclip damageModifier pedmodel skin skinSubmit skinReport weaponskin weaponskin_self weaponskinReport statebag
    --@ weaponEvent clearTasks explosion explosiveMelee particle particleAttach particleSpam fire fireAttach fireSpam
    --@ projectile projectileSpam damage entity entitySpam entityLimit entityUnauthorized pedClone vehicle portal
    --@ fastMelee meleeReach clearTasksPlayer honeypot farmEarly farmFar farmUnstarted
    --@ score takes only false here, its action is Score.Action
    --@ secureEvent is not listed here, each secured event picks its own action (SecureEvents below)
    --@ weaponHit, entityModel and entityAmbient (Weapons.OnHit, Entities.BlockedSets and Entities.Ambient) stay 'log' until you set them here
    --@ From raven_logs: logsStopped (the client stopped the log script), captureStopped (the client stopped the screen capture script),
    --@ captureBlocked (screen capture tests time out while the connection is fine)
    --@ From raven_guard: guardDecoy guardModifier guardAnim guardWeapon guardBones guardResource guardSilent guardMissing guardDevtools,
    --@ client reports that stay 'log' even when Action is 'kick'
    --@ From raven resources with the same name: crafting gameshop minigames optimize stealjobs billing gangsystem phone (used from far away, a win that was not possible,
    --@ a slip of somebody else, props that are not allowed). These and every other reason sent with the report export stay 'log' until you set them here
    --@ vehicleSpeed, godmodeHit, cameraFar, headNever, headWide and headOften (Movement.Vehicles, GodMode.OnHit, Camera and Melee.Heads) are guesses and can only be 'log' or false
    --@ false keeps a check quiet: no log, no console line, no action. What it blocks stays blocked
    --@ Every check punishes the player who sent the event, never the player something was attached to, so victims are not punished
    --@ Do not set 'kick' or 'ban' for speed, fly or skin, they rely on estimates (standing on someone else's boat or train, or two colluding witnesses). Read the logs first
    --@ The same goes for fastMelee, meleeReach, farmEarly and farmFar, which follow Action when it is 'kick' or 'ban'
    Actions = {
        logsStopped = 'kick',
        captureStopped = 'kick',
        guardDecoy = 'log',
        guardModifier = 'log',
        guardAnim = 'log',
        guardWeapon = 'log',
        guardBones = 'log',
        guardResource = 'log',
        guardSilent = 'log',
        guardMissing = 'log',
        guardDevtools = 'log',
        weaponHit = 'log',
        entityModel = 'log',
        entityAmbient = 'log',
        crafting = 'log',
        gameshop = 'log',
        minigames = 'log',
        optimize = 'log',
        stealjobs = 'log',
        -- teleport = 'kick',
        -- weaponEvent = 'kick',
    },
    KickMessage = "Disconnected by the server protection system",
    --@ Resource whose autoBan export takes 'ban' actions. raven_admin stores them with the rest of its bans. Default | 'raven_admin' @string
    BanResource = 'raven_admin',

    --@ Skip checks for groups in Config.AdminGroups. Default | true @boolean
    ExemptAdmins = true,
    --@ Do not log the same check for the same player again within this many ms. Default | 10000 @number
    FlagCooldown = 10000,

    --@ Adds the flags of a player up, for many small ones that mean little alone. Reason score, exports.raven_core:getAntiCheatScore(playerId)
    --@ Every flag that is written gives points, they fade to nothing within Minutes. Leaving and coming back does not empty it
    Score = {
        Enabled = false,
        --@ At Limit points: 'log' | 'kick'. Never a ban, a score is a guess. Watch it on 'log' for a while first
        Action = 'log',
        Limit = 100,
        Reasons = 3, --@ and at least this many different reasons, 2 or more. A group below is one reason
        Repeat = 2, --@ The same reason again counts at most this many times its points
        Minutes = 30,
        Default = 20, --@ Points of a reason that is not in the list
        --@ Points for each reason, 0 = does not count
        Points = {
            --@ Guesses that lag or somebody else can cause
            teleport = 10, speed = 10, fly = 10, fastMelee = 10, meleeReach = 10, farmEarly = 10, farmFar = 10,
            skin = 10, skinReport = 10, weaponskin = 10, weaponskinReport = 10, entityAmbient = 10, captureBlocked = 10,
            --@ Hardly ever happens to an honest player
            honeypot = 50, weaponEvent = 40, weaponHit = 30, entityModel = 30,
        },
        --@ Reasons with one cause count as one reason and give at most Max points together, always less than Limit
        --@ These three are built in, taking a reason out here changes nothing. A name of your own makes a new group and can take reasons out of them
        Groups = {
            --@ Told by the client of the player or by other players
            client = {
                Max = 40,
                Reasons = {
                    'guardDecoy', 'guardModifier', 'guardAnim', 'guardWeapon', 'guardBones', 'guardResource', 'guardSilent', 'guardMissing', 'guardDevtools',
                    'logsStopped', 'captureStopped', 'captureBlocked', 'skin', 'skinReport', 'weaponskin', 'weaponskin_self', 'weaponskinReport', 'ammo',
                },
            },
            --@ A bad connection can cause all of them
            connection = { Max = 40, Reasons = { 'speed', 'fly', 'fastMelee', 'meleeReach', 'farmEarly', 'farmFar' } },
            --@ A script that hides and protects a player without setAntiCheatExempt causes all of them
            hidden = { Max = 40, Reasons = { 'noclip', 'godmode', 'invisible' } },
        },
    },

    --@ What the server saw of a player before a flag: position, health, armour, weapon, vehicle and dimension of the last scan rounds
    --@ Goes with every flag to raven_logs as data, without raven_logs the newest ones are in the Discord log. Punishes nobody
    --@ exports.raven_core:getAntiCheatTrail(playerId) reads it at any time
    Trail = {
        Enabled = false,
        Rounds = 10, --@ Rounds kept for each player, 1 to 30. One round is Scan.Interval
    },

    --@ Scan round over every player on the server
    Scan = {
        Interval = 3000, --@ Time for one full round over all players, ms
        Slice = 64, --@ Players checked per frame (spreads the work so no single frame gets heavy)
    },

    --@ Teleport / fly / speed: compares positions between scan rounds
    Movement = {
        Enabled = true,
        TeleportDistance = 400.0, --@ Moving more than this many meters in one round counts as a teleport
        MaxFootSpeed = 14.0, --@ Highest horizontal speed on foot, m/s (normal running is about 7)
        MaxFallSpeed = 5.0, --@ Not counted while falling or rising faster than this (falling off buildings, parachuting)
        Strikes = 3, --@ Consecutive rounds over the limit before a flag
        SpawnGrace = 15000, --@ After loading in: no movement checks for this many ms. After a respawn: one long jump (to the hospital) is allowed within this many ms, other checks keep running
        SpawnTimeout = 60000, --@ If the client never reports a spawn within this many ms, checks start anyway
        DeadHealth = 0, --@ Health at or below this counts as dead (read by the server itself)
        RespawnMinDead = 10000, --@ The respawn jump is allowed only if the server saw the player dead for at least this many ms, so faking a death for a moment gives no free teleport
        MaxClimbSpeed = 8.0, --@ Rising vertically on foot faster than this for several rounds counts as flying (0 = off)
        --@ Teleports that are never flagged: xPlayer.setCoords, setDimension, every dimension move (teleport plus bucket change), admins
        --@ For scripts that teleport players on the client inside the same dimension (events, elevators, entering houses), pick one:
        --@   1) Call this on the server before the teleport  exports.raven_core:setAntiCheatExempt(playerId, 10000, 'movement')
        --@   2) Add the destination here. Teleports into or out of these zones are never flagged
        TeleportZones = {
            -- { coords = vector3(-1266.0, -3013.0, -48.5), radius = 150.0 },
        },
        --@ Cheaters pulling people together: if MassCount or more players are teleported to one spot within MassRadius at the same time
        --@ they are treated as victims, nobody is flagged, one combined log is written and the event 'esx:massTeleport' fires (0 = off)
        MassCount = 5,
        MassRadius = 40.0,
        --@ Drivers who are faster than their vehicle can be. Reason vehicleSpeed, a guess: always a log, whatever Actions says, and no points for Score
        --@ Exempt with 'movement'
        Vehicles = {
            Enabled = false,
            Strikes = 3, --@ Consecutive rounds over the limit before a flag, 2 or more
            MaxFallSpeed = 10.0, --@ Not counted while falling faster than this, m/s
            --@ Highest speed for each type, m/s (95 is 342 km/h). false = not checked. Raise it when your cars are tuned beyond that
            --@ Bicycles are bikes too, give them a speed in Models if you want them checked
            Max = { automobile = 95.0, bike = 85.0, boat = 60.0, heli = 95.0, plane = 130.0, submarine = 40.0 },
            --@ Models with a speed of their own, false = not checked
            Models = {
                -- voltic2 = 130.0,
                -- vigilante = false,
            },
        },
    },

    --@ Players whose camera stays far from their character. Reason cameraFar, a guess: always a log, whatever Actions says, and no points for Score
    --@ A script that shows a place far away (a drone, a security camera, an intro) tells the server before
    --@   exports.raven_core:setAntiCheatExempt(playerId, 60000, 'camera')  and with 0 when it is over
    --@ The cameras of the raven resources stay at the character and need nothing
    Camera = {
        Enabled = false,
        MaxDistance = 200.0, --@ Meters between camera and character
        Strikes = 5, --@ Consecutive rounds before a flag, 2 or more
    },

    --@ Abnormal abilities that the game syncs to the server
    Abilities = {
        Enabled = true,
        Strikes = 3,
        SuperJump = true, --@ Super jump
        NoClip = true, --@ Ped collision disabled continuously
        NoClipStrikes = 5,
        MaxWeaponDamage = 1.0, --@ Highest weapon damage modifier (adjust if your own scripts change it)
        MaxMeleeDamage = 1.0, --@ Highest melee damage modifier (abnormally strong punches)
        MinDefense = 1.0, --@ Lowest damage taken modifier (below this means taking abnormally little damage)
    },

    --@ Ped model must match the skin stored on the server (needs Config.Skin). Default | true @boolean
    PedModel = true,

    --@ Invisible: ped kept hidden
    Invisible = { Enabled = true, Strikes = 5 },
    --@ God mode: player kept invincible
    GodMode = {
        Enabled = true,
        Strikes = 5,
        --@ Players whose health and armour never change under fire. Reason godmodeHit, a guess: always a log, whatever Actions says, and no points for Score
        --@ Not for servers where players can not hurt each other. Exempt with 'godmode', also where a script of yours cancels hits
        OnHit = {
            Enabled = false,
            Hits = 3, --@ Hits of one player that changed nothing, 2 or more. At most one each second counts
            Shooters = 2, --@ So many different players need that many hits each, 2 or more, so nobody can get another player reported alone
            Span = 5000, --@ and over at least this many ms
            Pause = 15000, --@ Starts over after this many ms without a hit
            --@ Places where nobody takes damage
            Zones = {
                -- { coords = vector3(-265.0, -963.6, 31.2), radius = 60.0 },
            },
            --@ Weapons that do no or hardly any damage
            Ignore = { 'WEAPON_STUNGUN', 'WEAPON_STUNGUN_MP', 'WEAPON_SNOWBALL', 'WEAPON_BALL', 'WEAPON_FIREEXTINGUISHER', 'WEAPON_PETROLCAN' },
        },
    },
    --@ Armour and health above the set values
    Vitals = { Enabled = true, MaxArmour = 100, MaxHealth = 200 },

    --@ Spawned weapons: the weapon in hand is not in the server loadout
    Weapons = {
        Enabled = true,
        Strikes = 2,
        Remove = false, --@ Take the weapon away on detection
        --@ Weapons that other resources hand out without xPlayer.addWeapon
        Whitelist = {
            -- [`WEAPON_PETROLCAN`] = true,
        },
        --@ Checks the weapon of every hit. Reason weaponHit
        --@ Peds, vehicle weapons, collisions and bombs that go off later do not count. true = on with the values below
        OnHit = {
            Enabled = false,
            Hits = 3, --@ Hits with weapons that are not in the loadout before a flag
            Window = 30000, --@ within this many ms
            Grace = 5000, --@ A weapon the server just took away does not count for this many ms
            Block = false, --@ Also cancel these hits once Hits is reached
        },
    },

    --@ Game network events cheaters use against other players
    Events = {
        --@ Events of the game the server throws away before anybody gets them, no script sees them either. NAME = true
        --@ Turn on one at a time and play on it for a while, a script of yours may need it. A wrong name is told in the console
        --@ Needs in server.cfg: add_ace resource.raven_core command.block_net_game_event allow
        --@ and the same line with command.unblock_net_game_event, or a name you take out works again only after the server restarted
        EngineBlock = {
            -- GIVE_PICKUP_REWARDS_EVENT = true, --@ Rewards of a pickup given to another player
            -- ALTER_WANTED_LEVEL_EVENT = true, --@ Wanted level of another player
            -- KICK_VOTES_EVENT = true, --@ Votes to kick of the original online mode
            -- REPORT_MYSELF_EVENT = true, --@ Reports of the original online mode
            -- REPORT_CASH_SPAWN_EVENT = true, --@ The same, about money on the ground
        },
        BlockGiveWeapon = true, --@ giveWeaponEvent / removeWeaponEvent / removeAllWeaponsEvent
        BlockClearTasks = true, --@ clearPedTasksEvent with immediately (pulling people out of vehicles)
        --@ Soft clearPedTasksEvent aimed at another player's ped (cancelling what they do), reason clearTasksPlayer
        ClearTasks = {
            Enabled = true,
            Block = false, --@ Also cancel them (the immediately ones follow BlockClearTasks and stay reason clearTasks)
        },
        Explosions = {
            Enabled = true,
            MaxDamageScale = 1.0, --@ Highest damage scale allowed
            BlockInvisible = true, --@ Block invisible explosions
            Burst = 8, --@ Explosions allowed in a burst
            Refill = 2000, --@ One explosion of quota back every this many ms
            --@ Extra quota per explosion type, on top of Burst and Refill above. Left out = the set below, false = off
            --@ Weapons that fire faster than these on your server (custom launchers) need a higher Burst or a shorter Refill
            TypeLimits = {
                [0] = { Burst = 3, Refill = 4000 }, --@ Grenade
                [1] = { Burst = 4, Refill = 3000 }, --@ Grenade launcher
                [2] = { Burst = 3, Refill = 4000 }, --@ Sticky bomb
                [4] = { Burst = 3, Refill = 5000 }, --@ Rocket
                [5] = { Burst = 3, Refill = 3000 }, --@ Tank shell
                [18] = { Burst = 2, Refill = 10000 }, --@ Explosive bullet
                [32] = { Burst = 8, Refill = 1000 }, --@ Plane rocket
                [36] = { Burst = 2, Refill = 3000 }, --@ Railgun
                [38] = { Burst = 4, Refill = 3000 }, --@ Firework
                [43] = { Burst = 3, Refill = 4000 }, --@ Pipe bomb
            },
            Blocked = {
                -- [29] = true, -- explosion type number to block
            },
            --@ If filled, only the explosion types in this list are allowed (strictest, read the type numbers from the logs first)
            Allowed = {
                -- [7] = true,
            },
            MaxDistance = 400.0, --@ Block explosions further than this many meters from the sender (0 = off)
            BlockForeignOwner = true, --@ Block explosions that claim another player's ped as owner (framing)
            --@ Explosive punches or bullets: explosions on an unarmed player on foot, more than this many counts as cheating (0 = off)
            --@ Explosion types whose owner is not checked, because the vehicle or tank owner's machine reports them instead of the shooter (cars, boats, planes, pumps, gas tanks and so on)
            --@ Left out = the default set 6-17, 23, 26-31, 34, 37. If you set it, list every type you want exempt
            -- ForeignOwnerExempt = { [7] = true, [8] = true },
            UnarmedBurst = 2,
            UnarmedRefill = 10000,
            --@ Explosion types that need a weapon in the loadout first
            RequireWeapon = {
                -- [0] = { 'WEAPON_GRENADE' },
            },
        },

        --@ Particles synced to other players (spamming particles until others freeze, or attaching them to other players)
        Particles = {
            Enabled = true,
            Burst = 12, --@ Allowed in a burst
            Refill = 400, --@ One of quota back every this many ms
            MaxScale = 5.0, --@ Largest scale
            MaxDistance = 150.0, --@ Block when further than this many meters from the sender (0 = off)
            BlockOnOtherPlayers = true, --@ No particles attached to other players
            --@ Effect or asset hashes to block / to allow (if Allowed is filled, only those are allowed)
            Blocked = {
                -- [`scr_rcbarry2`] = true,
            },
            Allowed = {},
        },

        --@ Fires synced to other players (fire deals damage)
        Fires = {
            Enabled = true,
            Burst = 6,
            Refill = 1500,
            MaxDistance = 100.0,
            BlockOnOtherPlayers = true, --@ No fires on other players
        },

        --@ Projectiles (rockets, thrown explosives)
        Projectiles = {
            Enabled = true,
            Burst = 15,
            Refill = 300,
            CheckWeapon = false, --@ Require the weapon in the loadout (turn on once config/weapons.lua lists every weapon)
        },

        --@ Client-set damage above reality (one-punch kills)
        Damage = {
            Enabled = true,
            MaxDamage = 1000, --@ Highest damage per hit allowed (0 = off)
            MaxMeleeDamage = 200, --@ Highest unarmed damage per hit (0 = off)
        },
    },

    --@ Melee hits, read from the game's damage events on the server
    Melee = {
        Enabled = true,
        --@ Weapons counted as melee
        Weapons = {
            'WEAPON_UNARMED', 'WEAPON_KNUCKLE', 'WEAPON_KNIFE', 'WEAPON_DAGGER', 'WEAPON_SWITCHBLADE', 'WEAPON_MACHETE',
            'WEAPON_HATCHET', 'WEAPON_STONE_HATCHET', 'WEAPON_BATTLEAXE', 'WEAPON_BAT', 'WEAPON_GOLFCLUB', 'WEAPON_CROWBAR',
            'WEAPON_HAMMER', 'WEAPON_NIGHTSTICK', 'WEAPON_FLASHLIGHT', 'WEAPON_BOTTLE', 'WEAPON_POOLCUE', 'WEAPON_WRENCH',
        },
        --@ Your own versions of these weapons count too: every weapon in config/weapons.lua named after one of them, such as WEAPON_BAT_LV1 for WEAPON_BAT
        --@ It takes the name in Weapons, not its hash. A weapon of yours with a name of its own goes into Weapons above. false = only what is written there. Default | true @boolean
        Variants = true,
        --@ fastMelee: more than MaxHits melee hits within Window ms (a real fast combo lands about 4 in 2 seconds)
        Rate = {
            Enabled = true,
            MaxHits = 5,
            Window = 2000,
            Block = false, --@ Cancel the hits over the limit
        },
        --@ meleeReach: hits from further than a punch can reach (big head, stretched hitbox)
        --@ Allowed distance = MaxDistance + (attacker speed + target speed) * LagSeconds, hits from a vehicle are skipped
        Reach = {
            Enabled = true,
            MaxDistance = 6.0,
            LagSeconds = 0.25,
            MountedExtra = 3.0, --@ Extra meters when the attacker sits on a vehicle or is attached, speed comes from what they ride
            Strikes = 3, --@ Hits over the distance within Window ms before a flag
            Window = 30000,
            Block = false, --@ Cancel hits over the distance
        },
        --@ Where melee hits between players land and from where. Collects numbers and compares every player with all the others on the same weapon
        --@ Three guesses: always a log, whatever Actions says, and no points for Score. The command meleestats in the server console shows the numbers
        --@ Leave it on for some days and read the numbers before you change anything here
        Heads = {
            Enabled = false,
            Parts = { 20 }, --@ Body parts that count as the head, as the game numbers them. meleestats lists every part that was hit
            --@ headNever: a player who is hit a lot and hardly ever on the head, seen by several others. false turns it off
            Never = {
                Enabled = true,
                Expected = 12, --@ Judged once others would have taken this many head hits from the same number of hits, 5 or more
                Share = 0.1, --@ Reported with this share of the expected head hits or less
                Attackers = 3, --@ It takes the hits of this many different players, 2 or more, so nobody can get another player reported alone
                Baseline = 300, --@ Hits on others with the same weapon before anybody is judged, 50 or more. One player gives a fifth of it at most
            },
            --@ headWide: a player whose head hits often come from the side, from behind or from far. false turns it off
            Wide = {
                Enabled = true,
                Angle = 60, --@ Degrees the attacker is turned away from the target, 0 looks right at it, 180 the other way
                Distance = 2.5, --@ Meters between both. A hit over the angle or over the distance counts
                Heads = 30, --@ Judged every so many head hits, 10 or more
                Least = 10, --@ Reported with at least this many of them from wide or far
                Factor = 3, --@ and this many times as many as others have
                Baseline = 100, --@ Head hits of others with the same weapon before anybody is judged, 20 or more. One player gives a fifth of it at most
            },
            --@ headOften: a player who hits nearly only the head, from right in front as well. false turns it off
            Often = {
                Enabled = true,
                Hits = 100, --@ Judged every so many hits, 30 or more. Fewer says less: nobody is reported where others would have under 10 on the rest of the body
                Victims = 4, --@ on at least this many different players, 2 or more
                Factor = 4, --@ Reported when only a fourth of what others land on the rest of the body is left, or less. Others 25% on the head: from 82%
                Baseline = 300, --@ Hits of others with the same weapon before anybody is judged, 50 or more. One player gives a fifth of it at most
            },
        },
    },

    --@ Net events no real resource uses. Cheat menus fire them looking for old money exploits, so whoever sends one is cheating
    --@ A name is skipped when a resource with the name before ':' is installed. Never list an event a resource of yours handles
    --@ A resource installed under another folder name (esx_vehicleshop-main) is not matched, remove its events here
    --@ Other resources add more with exports.raven_core:addHoneypot('name:event')
    Honeypot = {
        Enabled = true,
        Events = {
            'esx_truckerjob:pay', 'esx_garbagejob:pay', 'esx_pizza:pay', 'esx_godirtyjob:pay', 'esx_banksecurity:pay',
            'esx_gopostaljob:pay', 'esx_carthief:pay', 'esx_ranger:pay', 'esx_fueldelivery:pay', 'esx_dmvschool:pay',
            'esx_slotmachine:sv:2', 'esx_vehicleshop:setVehicleOwned', 'esx_blanchisseur:washMoney', 'esx_moneywash:washMoney',
        },
    },

    --@ Net events other resources register with exports.raven_core:secureEvent(name, options, handler) or ESX.SecureEvent
    --@ These are the defaults, each event can set its own in options. See docs/api.md
    SecureEvents = {
        Rate = { Burst = 5, Refill = 1000 }, --@ Calls per player per event in a burst, one call back every Refill ms
        --@ Most arguments, longest string (also table keys), deepest table and most table entries counted over all arguments
        Payload = { Args = 8, String = 1024, Depth = 3, Entries = 64 },
        --@ What a failed check does: 'ignore' | 'log' | 'kick' | 'ban'. The handler never runs either way
        --@ loaded, alive and frozen happen to normal players (lag right after death or a freeze), so they are ignored by default
        Actions = {
            rate = 'log',
            payload = 'log',
            loaded = 'ignore',
            alive = 'ignore',
            frozen = 'ignore',
            distance = 'log',
            require = 'log',
        },
    },

    --@ Farm timing API (exports.raven_core:startFarm / claimFarm). The server starts the clock and refuses early or remote claims
    Farm = {
        Slack = 300, --@ ms a claim may come before the round ends (network jitter)
        Radius = 5.0, --@ Default distance from the farm spot, meters
        MaxWait = 60000, --@ A round left unclaimed this many ms after it ended runs out
        OneAtATime = true, --@ Starting a round cancels the player's other rounds
        --@ Which refusals raise a flag
        Log = {
            farmEarly = true, --@ Claimed before the round ended
            farmFar = true, --@ Started or claimed away from the spot
            farmUnstarted = true, --@ Claimed without a start
        },
    },

    --@ Spawned vehicles / objects / peds
    Entities = {
        Enabled = true,
        --@ Models that may never be created
        BlockedModels = {
            -- [`cargoplane`] = true,
        },
        --@ Ready lists of models, they are in config/server/modelsets.lua. Nobody can create them, whoever tries is reported as entityModel
        --@ What authorizeEntity or allowServerEntity allowed goes through
        BlockedSets = {
            hugeVehicles = false, --@ Planes, airships and the submarine, also those the game makes itself
            hugeScenery = false, --@ Ships, dock cranes, big wheels and windmills
            trackPieces = false, --@ Ramps, loops, tubes, building blocks and giant balls of the stunt races, jumps of the arena
        },
        --@ Limits random peds and vehicles on servers that have none. Reason entityAmbient
        --@ Only for servers without random peds and traffic (onesync_population false, or Config.Multipliers all 0). With them it stays off and the console says so
        Ambient = {
            Enabled = false,
            Peds = true,
            Vehicles = true,
            Burst = 5, --@ This many of one player are fine, a few can come from the game or a script
            Refill = 10000, --@ One more every this many ms
            Block = false, --@ Also refuse those over the quota
            TurnedOff = false, --@ true when a script of yours turns random peds and traffic off, the core can not see that
        },
        --@ Delete what a player created when a check kicks or bans them: peds, vehicles and objects their client scripts made
        --@ Stays in the world: what ESX.OneSync created, what authorizeEntity allowed, and vehicles another player sits in
        --@ Goes too: map props they knocked loose, and what a server script creates with CreateObject, CreatePed or CreateVehicle
        --@ without exports.raven_core:allowServerEntity(model) right before
        --@ Leave it off when a script creates vehicles players own on their client without authorizeEntity. Default | false @boolean
        CleanUp = false,
        --@ How many script entities one player may create in a burst
        Burst = 20,
        Refill = 1000,
        --@ Lock client entity creation per routing bucket
        --@ 'inactive' no lock | 'relaxed' clients may only create non-script entities (stops spawned cars and props) | 'strict' clients may create nothing
        --@ Only turn on relaxed once every garage and shop creates vehicles on the server (ESX.OneSync.SpawnVehicle)
        Lockdown = 'inactive',
        LockdownBuckets = { 0 },

        --@ Rules per type, applied to entities that a client script creates for everyone to see (CreatePed / CreateVehicle / CreateObject)
        --@   Mode  'allow' allowed | 'authorize' needs server permission first | 'block' never allowed
        --@   Legit scripts ask for permission on the server before telling the client to create:
        --@       exports.raven_core:authorizeEntity(playerId, 'adder')          -- 1 vehicle within 15 seconds
        --@       exports.raven_core:authorizeEntity(playerId, model, 3, 30000)  -- 3 entities within 30 seconds
        --@   Authorized entities skip every rule below
        --@   MaxPerPlayer  how many one player may have alive in the world
        Peds = {
            Mode = 'allow',
            MaxPerPlayer = 10,
            --@ Clients may not create peds with a player character model (used to pose as someone else). Default | true @boolean
            BlockFreemode = true,
        },
        Vehicles = {
            Mode = 'allow',
            MaxPerPlayer = 6,
            --@ Vehicle types clients may not create: automobile bike boat heli plane submarine trailer train
            BlockedTypes = {
                -- boat = true,
                -- plane = true,
                -- heli = true,
            },
        },
        --@ Objects cannot be told apart from map props a player knocked loose into synced entities, so all of them are counted
        --@ Keep entityLimit / entitySpam / entityUnauthorized on 'log' until you have seen real numbers on your server, and do not use 'authorize' for objects before testing
        Objects = {
            Mode = 'allow',
            MaxPerPlayer = 60,
        },
    },

    --@ Server convars the core sets at start (move them into server.cfg once tested)
    Convars = {
        sv_enableNetworkedPhoneExplosions = 'false', --@ Disable phone explosions (cheaters use them server-wide)
        -- sv_enableNetworkedSounds = 'false', --@ Stop clients playing sounds for everyone (cheaters spam noise)
        -- sv_enableNetworkedScriptEntityStates = 'false', --@ Stop clients freezing or hiding other players' entities
        -- sv_filterRequestControl = 2, --@ Stop clients taking control of vehicles with a driver (punching cars away, pulling cars). 4 = never allow
        -- sv_stateBagStrictMode = 'true', --@ Clients cannot write state bags of entities they do not own
    },
}
