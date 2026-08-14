Webhooks = {}

local EmbedColor = {
    Green = 3066993,
    Red = 15158332,
    Blue = 3447003,
    Yellow = 15844367,
    Grey = 9807270,
}

local function post(url, embed)
    if not url or url == '' then return end

    PerformHttpRequest(url, function() end, 'POST', json.encode({
        username = 'Appointment Creator',
        embeds = { embed },
    }), { ['Content-Type'] = 'application/json' })
end

function Webhooks.LogAppointment(pointWebhook, bookingRow)
    local embed = {
        title = 'New Appointment Request',
        color = EmbedColor.Blue,
        fields = {
            { name = 'Point', value = bookingRow.pointLabel, inline = true },
            { name = 'Job', value = bookingRow.job, inline = true },
            { name = 'Requester', value = bookingRow.requesterName, inline = true },
            { name = 'Subject', value = bookingRow.subject, inline = false },
            { name = 'Requested at', value = bookingRow.requestedAt, inline = true },
        },
        footer = { text = os.date('%d/%m/%Y %H:%M') },
    }

    post(pointWebhook, embed)
    post(Settings.webhooks.adminLogs, embed)
end

function Webhooks.LogAdmin(eventType, details)
    local fields = {}
    for key, value in pairs(details or {}) do
        fields[#fields + 1] = { name = key, value = tostring(value), inline = true }
    end

    post(Settings.webhooks.adminLogs, {
        title = 'Admin Event: ' .. eventType,
        color = EmbedColor.Yellow,
        fields = fields,
        footer = { text = os.date('%d/%m/%Y %H:%M') },
    })
end
