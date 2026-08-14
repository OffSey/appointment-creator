local currentPoints = {}

local function spawnPed(point)
    if not point.ped.enabled then return nil end

    local modelHash = GetHashKey(point.ped.model)
    RequestModel(modelHash)
    local attempts = 0
    while not HasModelLoaded(modelHash) and attempts < 200 do
        Wait(10)
        attempts = attempts + 1
    end

    if not HasModelLoaded(modelHash) then
        Warn(('appointment-creator: failed to load ped model %s for point %s'):format(point.ped.model, point.label))
        return nil
    end

    local ped = CreatePed(4, modelHash, point.coords.x, point.coords.y, point.coords.z - 1.0, point.coords.heading, false, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    FreezeEntityPosition(ped, true)
    SetEntityHeading(ped, point.coords.heading)
    TaskStartScenarioInPlace(ped, 'WORLD_HUMAN_STAND_IMPATIENT', 0, true)
    SetModelAsNoLongerNeeded(modelHash)

    return ped
end

local function spawnBlip(point)
    if not point.blip.enabled then return nil end

    local blip = AddBlipForCoord(point.coords.x, point.coords.y, point.coords.z)
    SetBlipSprite(blip, point.blip.sprite)
    SetBlipColour(blip, point.blip.color)
    SetBlipScale(blip, point.blip.scale)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(point.blip.label)
    EndTextCommandSetBlipName(blip)

    return blip
end

local function destroyEntities(pointId)
    local entity = PointEntities[pointId]
    if not entity then return end

    if entity.ped then
        DeletePed(entity.ped)
    end
    if entity.blip then
        RemoveBlip(entity.blip)
    end

    PointEntities[pointId] = nil
end

local function spawnEntities(point)
    PointEntities[point.id] = {
        ped = spawnPed(point),
        blip = spawnBlip(point),
    }
end

local function addPoint(point)
    currentPoints[point.id] = point
    spawnEntities(point)
    Target.AddPoint(point)
end

local function removePoint(pointId)
    Target.RemovePoint(pointId)
    destroyEntities(pointId)
    currentPoints[pointId] = nil
end

local function refreshPoint(point)
    Target.RemovePoint(point.id)
    destroyEntities(point.id)
    currentPoints[point.id] = point
    spawnEntities(point)
    Target.RefreshPoint(point)
end

function RebuildTargets(newTargetType)
    Target.ClearAll()
    Target = TargetModules[newTargetType] or TargetModules.standalone

    for _, point in pairs(currentPoints) do
        Target.AddPoint(point)
    end
end

RegisterNetEvent(AppointmentCreator.Events.PointsSync, function(points)
    local incomingIds = {}

    for _, point in ipairs(points) do
        incomingIds[point.id] = true

        if not currentPoints[point.id] then
            addPoint(point)
        elseif currentPoints[point.id].updatedAt ~= point.updatedAt then
            refreshPoint(point)
        else
            currentPoints[point.id] = point
        end
    end

    for pointId in pairs(currentPoints) do
        if not incomingIds[pointId] then
            removePoint(pointId)
        end
    end
end)

RegisterNetEvent(AppointmentCreator.Events.Interact, function(pointId)
    local point = currentPoints[pointId]
    if not point then return end

    SetNuiFocus(true, true)
    SendNUIMessage({
        action = 'booking:open',
        data = { point = point, locale = Locales[Settings.locale] },
    })
end)
