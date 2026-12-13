--@ Server-only file, players never see these values
--@ Every check runs on the server from the state the game syncs, nothing relies on client scripts
--@ Everything starts as 'log'. Watch the logs for a while before switching anything to 'kick'
Config.AntiCheat = {
    Enabled = true,

    --@ What to do on detection, 'log' | 'kick', used by every check not listed in Actions
    Action = 'log',
    --@ Per check override. Check names: teleport speed fly invisible godmode armour health weapon ammo
    --@ superjump noclip damageModifier pedmodel skin skinSubmit skinReport weaponskin weaponskin_self weaponskinReport statebag
    --@ weaponEvent clearTasks explosion explosiveMelee particle particleAttach particleSpam fire fireAttach fireSpam
    --@ projectile projectileSpam damage entity entitySpam entityLimit entityUnauthorized pedClone vehicle portal
    --@ From raven_logs: logsStopped (the client stopped the log script), captureStopped (the client stopped the screen capture script),
    --@ captureBlocked (screen capture tests time out while the connection is fine)
    --@ Every check punishes the player who sent the event, never the player something was attached to, so victims are not punished
    --@ Do not set 'kick' for speed, fly or skin, they rely on estimates (standing on someone else's boat or train, or two colluding witnesses). Read the logs first
    Actions = {
        logsStopped = 'kick',
        captureStopped = 'kick',
        -- teleport = 'kick',
        -- weaponEvent = 'kick',
    },
    KickMessage = "Disconnected by the server protection system",

    --@ Skip checks for groups in Config.AdminGroups. Default | true @boolean
    ExemptAdmins = true,
    --@ Do not log the same check for the same player again within this many ms. Default | 10000 @number
    FlagCooldown = 10000,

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
        --@   1) Call this on the server before the teleport  exports.es_extended:setAntiCheatExempt(playerId, 10000, 'movement')
        --@   2) Add the destination here. Teleports into or out of these zones are never flagged
        TeleportZones = {
            -- { coords = vector3(-1266.0, -3013.0, -48.5), radius = 150.0 },
        },
        --@ Cheaters pulling people together: if MassCount or more players are teleported to one spot within MassRadius at the same time
        --@ they are treated as victims, nobody is flagged, one combined log is written and the event 'esx:massTeleport' fires (0 = off)
        MassCount = 5,
        MassRadius = 40.0,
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
    GodMode = { Enabled = true, Strikes = 5 },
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
    },

    --@ Game network events cheaters use against other players
    Events = {
        BlockGiveWeapon = true, --@ giveWeaponEvent / removeWeaponEvent / removeAllWeaponsEvent
        BlockClearTasks = true, --@ clearPedTasksEvent with immediately (pulling people out of vehicles)
        Explosions = {
            Enabled = true,
            MaxDamageScale = 1.0, --@ Highest damage scale allowed
            BlockInvisible = true, --@ Block invisible explosions
            Burst = 8, --@ Explosions allowed in a burst
            Refill = 2000, --@ One explosion of quota back every this many ms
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

    --@ Spawned vehicles / objects / peds
    Entities = {
        Enabled = true,
        --@ Models that may never be created
        BlockedModels = {
            -- [`cargoplane`] = true,
        },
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
        --@       exports.es_extended:authorizeEntity(playerId, 'adder')          -- 1 vehicle within 15 seconds
        --@       exports.es_extended:authorizeEntity(playerId, model, 3, 30000)  -- 3 entities within 30 seconds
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
