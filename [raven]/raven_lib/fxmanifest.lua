fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_lib"
description "Shared libraries other raven resources load into their own scripts: storage, interaction points, store view and rob rules"
author "raven-clown"
version "1.0.0"

dependencies {
    "raven_core",
}

files {
    "shared/domain/points.lua",
    "shared/domain/robrules.lua",
    "shared/domain/storeview.lua",
    "adapters/points.lua",
    "points.lua",
}
