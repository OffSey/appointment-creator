math.randomseed(os.time())

Framework = FrameworkModules[Settings.framework] or FrameworkModules.standalone

Settings.Subscribe(function(newSettings)
    Framework = FrameworkModules[newSettings.framework] or FrameworkModules.standalone
    TriggerClientEvent(AppointmentCreator.Events.SettingsSync, -1, Settings.GetPublic())
end)

AddEventHandler('playerJoining', function()
    TriggerClientEvent(AppointmentCreator.Events.SettingsSync, source, Settings.GetPublic())
    TriggerClientEvent(AppointmentCreator.Events.PointsSync, source, Points.GetAllPublic())
end)

local function bootstrapPayload()
    return {
        points = Points.GetAll(),
        settings = Settings.GetPublic(),
        jobs = Framework.GetAllJobs(),
        locale = Locales[Settings.locale],
        targetOptions = { AppointmentCreator.Targets.OxTarget, AppointmentCreator.Targets.QbTarget, AppointmentCreator.Targets.Standalone },
        frameworkOptions = { AppointmentCreator.Frameworks.ESX, AppointmentCreator.Frameworks.QB, AppointmentCreator.Frameworks.Standalone },
    }
end

RegisterNetEvent(AppointmentCreator.Events.OpenManagement, function()
    local source = source

    if not Permissions.IsAllowed(source) then
        local aceLine = Permissions.BuildAceLine(source)
        Webhooks.LogAdmin('permission_denied', {
            player = Framework.GetPlayerName(source),
            identifier = Framework.GetIdentifier(source),
        })
        TriggerClientEvent(AppointmentCreator.Events.PermissionResult, source, { allowed = false, aceLine = aceLine, locale = Locales[Settings.locale] })
        return
    end

    TriggerClientEvent(AppointmentCreator.Events.PermissionResult, source, { allowed = true })
    TriggerClientEvent(AppointmentCreator.Events.BootstrapManagement, source, bootstrapPayload())
end)

RegisterNetEvent(AppointmentCreator.Events.CreatePoint, function(payload)
    local source = source
    if not Permissions.IsAllowed(source) then return end

    local point, err = Points.Create(payload)
    if not point then
        TriggerClientEvent(AppointmentCreator.Events.SettingsResult, source, { success = false, error = err })
        return
    end

    Webhooks.LogAdmin('point_created', { label = point.label, job = point.job, by = Framework.GetPlayerName(source) })
    TriggerClientEvent(AppointmentCreator.Events.SettingsResult, source, { success = true, points = Points.GetAll() })
end)

RegisterNetEvent(AppointmentCreator.Events.UpdatePoint, function(pointId, payload)
    local source = source
    if not Permissions.IsAllowed(source) then return end

    local point, err = Points.Update(pointId, payload)
    if not point then
        TriggerClientEvent(AppointmentCreator.Events.SettingsResult, source, { success = false, error = err })
        return
    end

    Webhooks.LogAdmin('point_updated', { label = point.label, job = point.job, by = Framework.GetPlayerName(source) })
    TriggerClientEvent(AppointmentCreator.Events.SettingsResult, source, { success = true, points = Points.GetAll() })
end)

RegisterNetEvent(AppointmentCreator.Events.DeletePoint, function(pointId)
    local source = source
    if not Permissions.IsAllowed(source) then return end

    local ok, err = Points.Delete(pointId)
    Webhooks.LogAdmin('point_deleted', { pointId = pointId, by = Framework.GetPlayerName(source) })
    TriggerClientEvent(AppointmentCreator.Events.SettingsResult, source, { success = ok, error = err, points = Points.GetAll() })
end)

RegisterNetEvent(AppointmentCreator.Events.SaveSettings, function(patch)
    local source = source
    if not Permissions.IsAllowed(source) then return end

    Settings.Apply(patch)
    Webhooks.LogAdmin('settings_updated', { by = Framework.GetPlayerName(source) })

    TriggerClientEvent(AppointmentCreator.Events.SettingsResult, source, { success = true, settings = Settings.GetPublic() })
    TriggerClientEvent(AppointmentCreator.Events.LocaleSync, -1, Locales[Settings.locale])
end)

RegisterNetEvent(AppointmentCreator.Events.SubmitBooking, function(pointId, subject, requestedAt, contactName, contactPhone)
    local source = source

    local bookingRow, err = Appointments.Create(source, pointId, subject, requestedAt, contactName, contactPhone)
    if not bookingRow then
        TriggerClientEvent(AppointmentCreator.Events.BookingResult, source, { success = false, error = err })
        return
    end

    TriggerClientEvent(AppointmentCreator.Events.BookingResult, source, { success = true })
end)

CreateThread(function()
    Wait(1000)
    TriggerClientEvent(AppointmentCreator.Events.SettingsSync, -1, Settings.GetPublic())
    TriggerClientEvent(AppointmentCreator.Events.PointsSync, -1, Points.GetAllPublic())
end)

Info('appointment-creator: server started')
