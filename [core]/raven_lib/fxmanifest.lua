fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_lib"
description "Shared libraries other raven resources load into their own scripts: storage, interaction points, animations, effects and props, short messages, store view, rob rules and money that survives a crash"
author "raven-clown"
version "1.12.0"

dependencies {
    "raven_core",
}

files {
    "adapters/act.lua",
    "adapters/effects.lua",
    "adapters/nearby.lua",
    "adapters/spots.lua",
    "adapters/hooks.lua",
    "adapters/locks.lua",
    "adapters/wallet.lua",
    "adapters/counters.lua",
    "adapters/places.lua",
    "shared/domain/notice.lua",
    "shared/domain/things.lua",
    "shared/domain/limits.lua",
    "shared/domain/marks.lua",
    "shared/domain/row.lua",
    "shared/domain/points.lua",
    "shared/domain/robrules.lua",
    "shared/domain/storage.lua",
    "shared/domain/storeview.lua",
    "adapters/points.lua",
    "points.lua",
}
