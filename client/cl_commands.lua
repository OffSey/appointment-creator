RegisterCommand('appointment-creator', function()
    TriggerServerEvent(AppointmentCreator.Events.OpenManagement)
end, false)
