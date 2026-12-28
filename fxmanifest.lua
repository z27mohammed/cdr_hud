fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'cdr_hud'
author 'Cedar Scripts'
description 'Clean, light, read-only HUD: health, armor, hunger, thirst, stress, stamina, oxygen, voice, speedometer, fuel, gear, seatbelt, compass. Qbox / QBCore / ESX. EN / IT / AR (RTL) / DE / FR / ES / PT-BR / TR / PL / NL. Support: discord.gg/N7MJxzhPAS'
version '1.1.1'
license 'MIT'

dependencies {
    'ox_lib',
}

ox_libs {
    'locale',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'bridge/client.lua',
    'client/main.lua',
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua',
}

ui_page 'web/index.html'

files {
    'locales/*.json',
    'web/index.html',
    'web/style.css',
    'web/app.js',
}
