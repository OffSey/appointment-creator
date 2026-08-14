fx_version 'cerulean'
games { 'gta5' }
lua54 'yes'

author 'OffSey'
description 'Job appointment booking system'
version '1.0.0'

ui_page 'web/build/index.html'

files {
    'web/build/index.html',
    'web/build/assets/*.js',
    'web/build/assets/*.css',
    'config/default_settings.json',
}

shared_scripts {
    'shared/sh_debug.lua',
    'shared/sh_constants.lua',
    'shared/sh_locale.lua',
    'locales/*.lua',
}

client_scripts {
    'modules/target/ox_target.lua',
    'modules/target/qb-target.lua',
    'modules/target/standalone.lua',
    'client/cl_main.lua',
    'client/cl_nui.lua',
    'client/cl_points.lua',
    'client/cl_commands.lua',
    'client/cl_permissions.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/sv_version.lua',
    'modules/framework/esx.lua',
    'modules/framework/qbcore.lua',
    'modules/framework/standalone.lua',
    'server/sv_settings.lua',
    'server/sv_permissions.lua',
    'server/sv_webhooks.lua',
    'server/sv_notify.lua',
    'server/sv_points.lua',
    'server/sv_appointments.lua',
    'server/sv_main.lua',
}