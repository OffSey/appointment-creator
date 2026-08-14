local placementActive = false
local placementPed = nil
local placementHeading = 0.0
local placementModel = nil

local function closeNui()
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'ui:close' })
end

local function destroyPlacementPed()
    if placementPed and DoesEntityExist(placementPed) then
        DeleteEntity(placementPed)
    end
    placementPed = nil
end

local function getControlLabel(control, fallback)
    local raw = GetControlInstructionalButton(0, control, true)
    local keyboardLetter = string.match(raw, '^t_(.+)$')
    if keyboardLetter then
        return keyboardLetter
    end
    return fallback or string.gsub(raw, '~[^~]*~', '')
end

local function spawnPlacementPed(model, coords, heading)
    local modelHash = GetHashKey(model)
    RequestModel(modelHash)
    local attempts = 0
    while not HasModelLoaded(modelHash) and attempts < 200 do
        Wait(10)
        attempts = attempts + 1
    end

    if not HasModelLoaded(modelHash) then
        return nil
    end

    local ped = CreatePed(4, modelHash, coords.x, coords.y, coords.z - 1.0, heading, false, true)
    SetEntityAlpha(ped, 140, false)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    FreezeEntityPosition(ped, true)
    SetModelAsNoLongerNeeded(modelHash)

    return ped
end

RegisterNetEvent(AppointmentCreator.Events.BootstrapManagement, function(payload)
    if payload.locale then
        Locales[Settings.locale] = payload.locale
    end

    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'management:open', data = payload })
end)

RegisterNetEvent(AppointmentCreator.Events.SettingsResult, function(result)
    SendNUIMessage({ action = 'management:result', data = result })
end)

RegisterNetEvent(AppointmentCreator.Events.BookingResult, function(result)
    SendNUIMessage({ action = 'booking:result', data = result })
end)

RegisterNUICallback('appointment-creator:closeUI', function(_, cb)
    closeNui()
    cb({})
end)

RegisterNUICallback('appointment-creator:submitBooking', function(data, cb)
    TriggerServerEvent(AppointmentCreator.Events.SubmitBooking, data.pointId, data.subject, data.requestedAt, data.contactName, data.contactPhone)
    cb({})
end)

RegisterNUICallback('appointment-creator:createPoint', function(data, cb)
    TriggerServerEvent(AppointmentCreator.Events.CreatePoint, data)
    cb({})
end)

RegisterNUICallback('appointment-creator:updatePoint', function(data, cb)
    TriggerServerEvent(AppointmentCreator.Events.UpdatePoint, data.pointId, data.payload)
    cb({})
end)

RegisterNUICallback('appointment-creator:deletePoint', function(data, cb)
    TriggerServerEvent(AppointmentCreator.Events.DeletePoint, data.pointId)
    cb({})
end)

RegisterNUICallback('appointment-creator:saveSettings', function(data, cb)
    TriggerServerEvent(AppointmentCreator.Events.SaveSettings, data)
    cb({})
end)

RegisterNUICallback('appointment-creator:previewLocale', function(data, cb)
    SendNUIMessage({
        action = 'locale:preview',
        data = { locale = data.locale, table = Locales[data.locale] },
    })
    cb({})
end)

RegisterNUICallback('appointment-creator:enterPlacementMode', function(data, cb)
    placementActive = true
    placementHeading = GetEntityHeading(PlayerPedId())
    placementModel = data.pedModel
    SetNuiFocus(false, false)

    SendNUIMessage({
        action = 'placement:hud',
        data = {
            visible = true,
            confirmKey = getControlLabel(38, 'E'),
            cancelKey = getControlLabel(202, 'Backspace'),
        },
    })

    cb({})
end)

RegisterNUICallback('appointment-creator:exitPlacementMode', function(_, cb)
    placementActive = false
    destroyPlacementPed()
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'placement:hud', data = { visible = false } })
    cb({})
end)

RegisterNUICallback('appointment-creator:getCurrentPosition', function(_, cb)
    local playerPed = PlayerPedId()
    local coords = GetEntityCoords(playerPed)
    local heading = GetEntityHeading(playerPed)

    SendNUIMessage({
        action = 'placement:currentPosition',
        data = { x = coords.x, y = coords.y, z = coords.z, heading = heading },
    })
    cb({})
end)

CreateThread(function()
    while true do
        local sleep = 500

        if placementActive then
            sleep = 0
            local playerPed = PlayerPedId()
            local forward = GetEntityForwardVector(playerPed)
            local base = GetEntityCoords(playerPed)
            local previewCoords = base + forward * 1.5

            if placementModel then
                if not placementPed then
                    placementPed = spawnPlacementPed(placementModel, previewCoords, placementHeading)
                else
                    SetEntityCoords(placementPed, previewCoords.x, previewCoords.y, previewCoords.z - 1.0, false, false, false, false)
                    SetEntityHeading(placementPed, placementHeading)
                end
            end

            DisableControlAction(0, 14, true)
            DisableControlAction(0, 15, true)

            if IsDisabledControlJustPressed(0, 14) then
                placementHeading = (placementHeading + 15.0) % 360.0
            elseif IsDisabledControlJustPressed(0, 15) then
                placementHeading = (placementHeading - 15.0) % 360.0
            end

            if IsControlJustPressed(0, 38) then
                placementActive = false
                destroyPlacementPed()
                SetNuiFocus(true, true)
                SendNUIMessage({ action = 'placement:hud', data = { visible = false } })
                SendNUIMessage({
                    action = 'placement:confirmed',
                    data = { x = previewCoords.x, y = previewCoords.y, z = base.z, heading = placementHeading },
                })
            elseif IsControlJustPressed(0, 202) then
                placementActive = false
                destroyPlacementPed()
                SetNuiFocus(true, true)
                SendNUIMessage({ action = 'placement:hud', data = { visible = false } })
                SendNUIMessage({ action = 'placement:cancelled' })
            end
        end

        Wait(sleep)
    end
end)
