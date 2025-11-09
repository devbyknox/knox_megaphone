fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'knox'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config/config.lua'
}

client_scripts {
    'client/client.lua',
    'client/cl_car.lua',
}

dependencies {
    'es_extended',
    'ox_inventory',
    'pma-voice'
}