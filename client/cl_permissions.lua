RegisterNetEvent(AppointmentCreator.Events.PermissionResult, function(result)
    if result.locale then
        Locales[Settings.locale] = result.locale
    end

    if not result.allowed then
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'permissionDenied:open',
            data = { aceLine = result.aceLine, locale = Locales[Settings.locale] },
        })
    end
end)
