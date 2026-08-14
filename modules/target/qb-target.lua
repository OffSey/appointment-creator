TargetModules = TargetModules or {}

local registered = {}

TargetModules['qb-target'] = {
    AddPoint = function(point)
        local zoneName = 'appointment_point_' .. point.id
        if registered[point.id] then return end

        local entity = PointEntities[point.id]

        if entity and entity.ped then
            exports['qb-target']:AddTargetEntity(entity.ped, {
                options = {
                    {
                        type = 'client',
                        event = AppointmentCreator.Events.Interact,
                        icon = 'fas fa-calendar-check',
                        label = point.targetLabel,
                        pointId = point.id,
                    },
                },
                distance = point.interactionDistance,
            })
        else
            exports['qb-target']:AddBoxZone(zoneName, vector3(point.coords.x, point.coords.y, point.coords.z), 1.5, 1.5, {
                name = zoneName,
                heading = point.coords.heading,
                debugPoly = false,
                minZ = point.coords.z - 1.0,
                maxZ = point.coords.z + 1.0,
            }, {
                options = {
                    {
                        type = 'client',
                        event = AppointmentCreator.Events.Interact,
                        icon = 'fas fa-calendar-check',
                        label = point.targetLabel,
                        pointId = point.id,
                    },
                },
                distance = point.interactionDistance,
            })
        end

        registered[point.id] = zoneName
    end,

    RemovePoint = function(pointId)
        if not registered[pointId] then return end

        local entity = PointEntities[pointId]
        if entity and entity.ped then
            exports['qb-target']:RemoveTargetEntity(entity.ped)
        else
            exports['qb-target']:RemoveZone(registered[pointId])
        end

        registered[pointId] = nil
    end,

    RefreshPoint = function(point)
        TargetModules['qb-target'].RemovePoint(point.id)
        TargetModules['qb-target'].AddPoint(point)
    end,

    ClearAll = function()
        for pointId in pairs(registered) do
            TargetModules['qb-target'].RemovePoint(pointId)
        end
    end,
}
