Points = {}

local function generateId()
    return string.format('%08x-%04x-%04x-%04x-%012x',
        math.random(0, 0xffffffff),
        math.random(0, 0xffff),
        math.random(0, 0xffff),
        math.random(0, 0xffff),
        math.random(0, 0xffffffffffff)
    )
end

local function toPublicPoint(point)
    return {
        id = point.id,
        label = point.label,
        job = point.job,
        coords = point.coords,
        ped = point.ped,
        blip = point.blip,
        targetLabel = point.targetLabel,
        interactionDistance = point.interactionDistance,
        createdAt = point.createdAt,
        updatedAt = point.updatedAt,
    }
end

function Points.GetAllPublic()
    local publicPoints = {}
    for _, point in ipairs(Settings.points) do
        publicPoints[#publicPoints + 1] = toPublicPoint(point)
    end
    return publicPoints
end

local function broadcastPoints()
    TriggerClientEvent(AppointmentCreator.Events.PointsSync, -1, Points.GetAllPublic())
end

local function validatePoint(payload)
    if type(payload.label) ~= 'string' or payload.label == '' then return false, 'invalid_label' end
    if type(payload.job) ~= 'string' or payload.job == '' then return false, 'invalid_job' end
    if type(payload.coords) ~= 'table' then return false, 'invalid_coords' end
    if type(payload.coords.x) ~= 'number' or type(payload.coords.y) ~= 'number' or type(payload.coords.z) ~= 'number' then
        return false, 'invalid_coords'
    end
    if type(payload.webhook) ~= 'string' or payload.webhook == '' then return false, 'invalid_webhook' end
    return true
end

function Points.Create(payload)
    local ok, err = validatePoint(payload)
    if not ok then return nil, err end

    local point = {
        id = generateId(),
        label = payload.label,
        job = payload.job,
        webhook = payload.webhook,
        coords = {
            x = payload.coords.x,
            y = payload.coords.y,
            z = payload.coords.z,
            heading = payload.coords.heading or 0.0,
        },
        ped = {
            enabled = payload.ped and payload.ped.enabled or false,
            model = payload.ped and payload.ped.model or 's_m_y_cop_01',
        },
        blip = {
            enabled = payload.blip and payload.blip.enabled or false,
            sprite = payload.blip and payload.blip.sprite or 1,
            color = payload.blip and payload.blip.color or 3,
            scale = payload.blip and payload.blip.scale or 0.8,
            label = payload.blip and payload.blip.label or payload.label,
        },
        targetLabel = payload.targetLabel or _L('target.default_label'),
        interactionDistance = payload.interactionDistance or 2.5,
        createdAt = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        updatedAt = os.date('!%Y-%m-%dT%H:%M:%SZ'),
    }

    Settings.points[#Settings.points + 1] = point
    Settings.PersistPoints()
    broadcastPoints()

    return point
end

function Points.Update(pointId, payload)
    for index, point in ipairs(Settings.points) do
        if point.id == pointId then
            point.label = payload.label or point.label
            point.job = payload.job or point.job
            point.webhook = payload.webhook or point.webhook
            point.targetLabel = payload.targetLabel or point.targetLabel
            point.interactionDistance = payload.interactionDistance or point.interactionDistance

            if payload.coords then
                point.coords.x = payload.coords.x or point.coords.x
                point.coords.y = payload.coords.y or point.coords.y
                point.coords.z = payload.coords.z or point.coords.z
                point.coords.heading = payload.coords.heading or point.coords.heading
            end

            if payload.ped then
                point.ped.enabled = payload.ped.enabled
                point.ped.model = payload.ped.model or point.ped.model
            end

            if payload.blip then
                point.blip.enabled = payload.blip.enabled
                point.blip.sprite = payload.blip.sprite or point.blip.sprite
                point.blip.color = payload.blip.color or point.blip.color
                point.blip.scale = payload.blip.scale or point.blip.scale
                point.blip.label = payload.blip.label or point.blip.label
            end

            point.updatedAt = os.date('!%Y-%m-%dT%H:%M:%SZ')

            Settings.points[index] = point
            Settings.PersistPoints()
            broadcastPoints()

            return point
        end
    end

    return nil, 'point_not_found'
end

function Points.Delete(pointId)
    for index, point in ipairs(Settings.points) do
        if point.id == pointId then
            table.remove(Settings.points, index)
            Settings.PersistPoints()
            broadcastPoints()
            return true
        end
    end

    return false, 'point_not_found'
end

function Points.Get(pointId)
    for _, point in ipairs(Settings.points) do
        if point.id == pointId then
            return point
        end
    end
    return nil
end

function Points.GetAll()
    return Settings.points
end
