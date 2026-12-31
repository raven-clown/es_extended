fx_version 'cerulean'

game 'gta5'
description 'raven_core, a framework core based on ESX Legacy'
lua54 'yes'
version '3.24.0'
raven_release '1.1.1'

shared_scripts {
    'locale.lua',

    'config/general.lua',
    'config/player.lua',
    'config/game.lua',
    'config/inventory.lua',
    'config/compat.lua',
    'config/itemlimits.lua',
    'config/itemuses.lua',
    'config/weapons.lua',
    'config/weaponskins.lua',
    'config/skin.lua',
    'config/dimensions.lua',
    'config/status.lua',
    'config/functions.lua',
    'config/commands.lua',

    'shared/main.lua',
    'shared/functions.lua',
    'shared/modules/*.lua',
}

server_scripts {
    'console.lua',
    '@oxmysql/lib/MySQL.lua',

    'config/server/*.lua',

    'server/common.lua',
    'server/modules/updates.lua',
    'server/modules/console.lua',
    'server/modules/ledger.lua',
    'server/modules/guard.lua',
    'server/modules/callback.lua',
    'server/modules/migrations.lua',
    'server/main.lua',
    'server/modules/logs.lua',

    'server/classes/player/players.lua',
    'server/modules/itemuses.lua',
    'server/modules/save.lua',
    'server/modules/charhold.lua',
    'server/loaded.lua',
    'server/modules/compat.lua',

    'server/modules/onesync.lua',
    'server/classes/vehicle.lua',
    'server/modules/commands.lua',
    'server/modules/itemrules.lua',
    'server/modules/itemguards.lua',
    'server/modules/moneyguards.lua',
    'server/modules/itemlimits.lua',
    'server/modules/plates.lua',
    'server/modules/inventory.lua',
    'server/modules/reads.lua',
    'server/modules/catalog.lua',
    'server/modules/weaponskins.lua',
    'server/modules/ranks.lua',
    'server/modules/skin.lua',
    'server/modules/dimensions.lua',
    'server/modules/status.lua',
    'server/modules/duty.lua',
    'server/modules/paycheck.lua',
    'server/modules/leftovers.lua',
    'server/modules/trail.lua',
    'server/modules/punish.lua',
    'server/modules/score.lua',
    'server/modules/ambient.lua',
    'server/modules/modelsets.lua',
    'server/modules/guesses.lua',
    'server/modules/anticheat.lua',
    'server/modules/weaponhits.lua',
    'server/modules/engineblock.lua',
    'server/modules/explosions.lua',
    'server/modules/meleeweapons.lua',
    'server/modules/combat.lua',
    'server/modules/godhits.lua',
    'server/modules/meleeheads.lua',
    'server/modules/honeypot.lua',
    'server/modules/farm.lua',
    'server/modules/secure.lua',
}

client_scripts {
    'client/main.lua',
    'client/functions.lua',

    'client/modules/wrapper.lua',
    'client/modules/callback.lua',
    'client/modules/notify.lua',
    'client/modules/adjustments.lua',
    'client/modules/points.lua',

    'client/modules/weaponskins.lua',
    'client/modules/skin.lua',
    'client/modules/dimensions.lua',
    'client/modules/status.lua',
    'client/modules/catalog.lua',
    'client/modules/events.lua',

    'client/modules/actions.lua',
    'client/modules/death.lua',
    'client/modules/interactions.lua',
    'client/modules/scaleform.lua',
    'client/modules/streaming.lua',
}

ui_page 'html/ui.html'

files {
    'imports.lua',
    'locale.lua',
    'locales/*.lua',
    'locale.js',

    'html/ui.html',

    'html/css/app.css',

    'html/js/mustache.min.js',
    'html/js/wrapper.js',
    'html/js/app.js',

    'html/fonts/pdown.ttf',
    'html/fonts/bankgothic.ttf',

    'client/imports/*.lua',
    'core.lua',
    'lib/itempieces.lua',
    'lib/player.lua',
}

dependencies {
    '/server:10188',
    '/onesync',
    '/native:0x6AE51D4B',
    '/native:0xA61C8FC6',
    'oxmysql',
}
