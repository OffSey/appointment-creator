Appointments = {}

function Appointments.Create(source, pointId, subject, requestedAt, contactName, contactPhone)
    local point = Points.Get(pointId)
    if not point then
        return nil, 'invalid_point'
    end

    if type(subject) ~= 'string' or subject == '' or #subject > 255 then
        return nil, 'invalid_subject'
    end

    if type(requestedAt) ~= 'string' or requestedAt == '' then
        return nil, 'invalid_date'
    end

    if type(contactName) ~= 'string' or contactName == '' or #contactName > 100 then
        return nil, 'invalid_contact_name'
    end

    if contactPhone ~= nil and (type(contactPhone) ~= 'string' or #contactPhone > 30) then
        return nil, 'invalid_contact_phone'
    end

    local requesterIdentifier = Framework.GetIdentifier(source)
    local requesterUsername = GetPlayerName(source)

    local insertId = MySQL.insert.await(
        'INSERT INTO appointment_creator_bookings (point_id, point_label, job, requester_identifier, requester_name, contact_name, contact_phone, subject, requested_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
        { point.id, point.label, point.job, requesterIdentifier, requesterUsername, contactName, contactPhone, subject, requestedAt }
    )

    if not insertId then
        return nil, 'database_error'
    end

    local bookingRow = {
        id = insertId,
        pointLabel = point.label,
        job = point.job,
        requesterName = ('%s (%s)'):format(requesterUsername, requesterIdentifier),
        contactName = contactName,
        contactPhone = contactPhone,
        subject = subject,
        requestedAt = requestedAt,
    }

    Notify.JobOfNewBooking(point, subject)
    Notify.RequesterConfirmed(source, subject)
    Webhooks.LogAppointment(point.webhook, bookingRow)

    return bookingRow
end

function Appointments.GetHistory(job, status)
    if job and status then
        return MySQL.query.await(
            'SELECT * FROM appointment_creator_bookings WHERE job = ? AND status = ? ORDER BY requested_at DESC',
            { job, status }
        )
    elseif job then
        return MySQL.query.await(
            'SELECT * FROM appointment_creator_bookings WHERE job = ? ORDER BY requested_at DESC',
            { job }
        )
    end

    return MySQL.query.await('SELECT * FROM appointment_creator_bookings ORDER BY requested_at DESC')
end

function Appointments.UpdateStatus(source, bookingId, status)
    local handlerIdentifier = Framework.GetIdentifier(source)
    local handlerUsername = GetPlayerName(source)

    MySQL.update.await(
        'UPDATE appointment_creator_bookings SET status = ?, handled_by_identifier = ?, handled_by_name = ?, handled_at = NOW() WHERE id = ?',
        { status, handlerIdentifier, handlerUsername, bookingId }
    )
end
