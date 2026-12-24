fx_version "cerulean"
game "gta5"
lua54 "yes"

name "raven_phone_example"
description "Two apps for raven_phone: one of rows, one with a web page of its own"
version "1.0.0"

dependency "raven_phone"

server_script "server.lua"
client_script "client.lua"

files {
    "html/races.html",
}
