TargetModules = TargetModules or {}

local registered = {}
local activePointId = nil

local function showHelpNotification(text)
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayHelp(0, false, true, -1)
end

local function distanceToPoint(point)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local pointCoords = vector3(point.coords.x, point.coords.y, point.coords.z)
    return #(playerCoords - pointCoords)
end

CreateThread(function()
    while true do
        local sleep = 500
        local nearestId, nearestDistance = nil, nil

        for pointId, point in pairs(registered) do
            local dist = distanceToPoint(point)
            if dist <= point.interactionDistance and (not nearestDistance or dist < nearestDistance) then
                nearestId, nearestDistance = pointId, dist
            end
        end

        activePointId = nearestId

        if activePointId then
            sleep = 0
            local point = registered[activePointId]

            showHelpNotification(_L('target.interact_hint'))

            if IsControlJustPressed(0, 38) then
                TriggerEvent(AppointmentCreator.Events.Interact, activePointId)
                Wait(500)
            end
        end

        Wait(sleep)
    end
end)

TargetModules.standalone = {
    AddPoint = function(point)
        registered[point.id] = point
    end,

    RemovePoint = function(pointId)
        registered[pointId] = nil
        if activePointId == pointId then
            activePointId = nil
        end
    end,

    RefreshPoint = function(point)
        registered[point.id] = point
    end,

    ClearAll = function()
        registered = {}
        activePointId = nil
    end,
}
