Settings = {
    framework = 'standalone',
    target = 'standalone',
    locale = 'en',
    debug = false,
}

Target = TargetModules.standalone

PointEntities = {}

function ApplyClientSettings(newSettings)
    Settings.framework = newSettings.framework
    Settings.locale = newSettings.locale
    Settings.debug = newSettings.debug

    if newSettings.target ~= Settings.target then
        Settings.target = newSettings.target
        RebuildTargets(newSettings.target)
    end
end

RegisterNetEvent('appointment-creator:notify', function(message, notifyType)
    SendNUIMessage({ action = 'toast:show', data = { message = message, notifyType = notifyType } })
end)

RegisterNetEvent(AppointmentCreator.Events.SettingsSync, function(newSettings)
    ApplyClientSettings(newSettings)
end)

RegisterNetEvent(AppointmentCreator.Events.LocaleSync, function(localeTable)
    Locales[Settings.locale] = localeTable
end)

Info('appointment-creator: client started')
