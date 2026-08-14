Notify = {}

function Notify.JobOfNewBooking(point, subject)
    if not Settings.notifications.notifyJobOnCreate then return end

    local targets = Framework.GetOnlinePlayersByJob(point.job)
    local message = _L('notify.new_booking', point.label, subject)

    for _, target in ipairs(targets) do
        Framework.NotifyPlayer(target, message, 'info')
    end
end

function Notify.RequesterConfirmed(source, subject)
    Framework.NotifyPlayer(source, _L('notify.booking_confirmed', subject), 'success')
end
