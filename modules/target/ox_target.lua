TargetModules = TargetModules or {}

local registered = {}

TargetModules.ox_target = {
    AddPoint = function(point)
        if registered[point.id] then return end

        local entity = PointEntities[point.id]
        local netId = entity and entity.ped

        if netId then
            exports.ox_target:addLocalEntity(netId, {
                {
                    name = 'appointment_point_' .. point.id,
                    icon = 'fa-solid fa-calendar-check',
                    label = point.targetLabel,
                    distance = point.interactionDistance,
                    onSelect = function()
                        TriggerEvent(AppointmentCreator.Events.Interact, point.id)
                    end,
                },
            })
        else
            exports.ox_target:addBoxZone({
                coords = vector3(point.coords.x, point.coords.y, point.coords.z),
                size = vector3(1.5, 1.5, 2.0),
                rotation = point.coords.heading,
                debug = false,
                options = {
                    {
                        name = 'appointment_point_' .. point.id,
                        icon = 'fa-solid fa-calendar-check',
                        label = point.targetLabel,
                        distance = point.interactionDistance,
                        onSelect = function()
                            TriggerEvent(AppointmentCreator.Events.Interact, point.id)
                        end,
                    },
                },
            })
        end

        registered[point.id] = true
    end,

    RemovePoint = function(pointId)
        if not registered[pointId] then return end

        local entity = PointEntities[pointId]
        if entity and entity.ped then
            exports.ox_target:removeLocalEntity(entity.ped, 'appointment_point_' .. pointId)
        else
            exports.ox_target:removeZone('appointment_point_' .. pointId)
        end

        registered[pointId] = nil
    end,

    RefreshPoint = function(point)
        TargetModules.ox_target.RemovePoint(point.id)
        TargetModules.ox_target.AddPoint(point)
    end,

    ClearAll = function()
        for pointId in pairs(registered) do
            TargetModules.ox_target.RemovePoint(pointId)
        end
    end,
}
