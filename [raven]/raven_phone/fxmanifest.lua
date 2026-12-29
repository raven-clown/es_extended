fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_phone"
description "A phone: lock and home screen, calls, messages, contacts, pictures from outside the game, clock, calendar, notes, weather, calculator, a world chat with stories, music, a bank app for raven_banking, bills of raven_billing and an app store other resources add their apps to"
author "raven-clown"
version "1.10.0"

dependencies {
    "raven_core",
    "oxmysql",
    "raven_lib",
}

shared_scripts {
    "@raven_lib/shared/domain/notice.lua",
    "@raven_lib/adapters/hooks.lua",
    "config/config.general.lua",
    "config/config.features.lua",
    "config/config.models.lua",
    "config/config.apps.lua",
    "config/config.pictures.lua",
    "config/config.camera.lua",
    "config/config.messages.lua",
    "config/config.calls.lua",
    "config/config.plans.lua",
    "config/config.bank.lua",
    "config/config.share.lua",
    "config/config.shops.lua",
    "config/config.billing.lua",
    "config/config.feed.lua",
    "config/config.stories.lua",
    "config/config.music.lua",
    "config/config.sounds.lua",
    "config/config.motion.lua",
    "config/config.weather.lua",
    "config/config.locale.lua",
    "config/config.events.lua",
    "shared/domain/text.lua",
    "shared/domain/number.lua",
    "shared/domain/settings.lua",
    "shared/domain/apps.lua",
    "shared/domain/chat.lua",
    "shared/domain/call.lua",
    "shared/domain/plan.lua",
    "shared/domain/money.lua",
    "shared/domain/post.lua",
    "shared/domain/shop.lua",
    "shared/domain/due.lua",
    "shared/domain/view.lua",
}

client_scripts {
    "config/functions/config.framework.client.lua",
    "config/functions/config.functions.client.lua",
    "config/functions/config.voice.client.lua",
    "client/hand.lua",
    "client/around.lua",
    "client/shops.lua",
    "client/camera.lua",
    "client/apps.lua",
    "client/main.lua",
}

server_scripts {
    "@raven_core/console.lua",
    "@oxmysql/lib/MySQL.lua",
    "config/config.database.lua",
    "config/config.database.talk.lua",
    "config/config.database.plans.lua",
    "config/config.database.bills.lua",
    "config/config.database.feed.lua",
    "config/config.database.stories.lua",
    "config/config.database.shops.lua",
    "config/config.database.billing.lua",
    "config/config.database.music.lua",
    "config/config.database.staff.lua",
    "config/config.database.pictures.lua",
    "shared/domain/secret.lua",
    "shared/domain/sign.lua",
    "config/functions/config.framework.server.lua",
    "config/functions/config.functions.server.lua",
    "config/functions/config.storage.server.lua",
    "config/functions/config.voice.server.lua",
    "config/functions/config.bank.server.lua",
    "config/functions/config.billing.server.lua",
    "config/functions/config.music.server.lua",
    "shared/domain/picture.lua",
    "shared/domain/song.lua",
    "shared/domain/quota.lua",
    "shared/domain/plain.lua",
    "server/use.lua",
    "server/people.lua",
    "server/outbox.lua",
    "server/music.lua",
    "server/playlists.lua",
    "server/chats.lua",
    "server/calls.lua",
    "server/staff.lua",
    "server/around.lua",
    "server/plans.lua",
    "server/bank.lua",
    "server/orders.lua",
    "server/bills.lua",
    "server/cards.lua",
    "server/envelopes.lua",
    "server/billing.lua",
    "server/share.lua",
    "server/shops.lua",
    "server/circle.lua",
    "server/feed.lua",
    "server/stories.lua",
    "server/pictures.lua",
    "server/albums.lua",
    "server/apps.lua",
    "server/main.lua",
}

ui_page "html/index.html"

files {
    "html/index.html",
    "html/custom.css",
    "html/addon.js",
    "html/addon.css",
    "html/assets/*.*",
    "html/img/*.*",
}
