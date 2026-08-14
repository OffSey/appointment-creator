FrameworkModules = FrameworkModules or {}

local ESX = nil

local function getESX()
    if ESX then return ESX end
    ESX = exports['es_extended']:getSharedObject()
    return ESX
end

FrameworkModules.esx = {
    GetPlayerJob = function(source)
        local xPlayer = getESX().GetPlayerFromId(source)
        if not xPlayer then return nil end
        return xPlayer.job.name
    end,

    GetPlayerName = function(source)
        local xPlayer = getESX().GetPlayerFromId(source)
        if not xPlayer then return ('Player %s'):format(source) end
        return xPlayer.getName()
    end,

    GetIdentifier = function(source)
        local xPlayer = getESX().GetPlayerFromId(source)
        if not xPlayer then return GetPlayerIdentifierByType(source, 'license') end
        return xPlayer.identifier
    end,

    GetOnlinePlayersByJob = function(jobName)
        local matches = {}
        local players = getESX().GetPlayers()
        for _, playerId in ipairs(players) do
            local xPlayer = getESX().GetPlayerFromId(playerId)
            if xPlayer and xPlayer.job.name == jobName then
                matches[#matches + 1] = playerId
            end
        end
        return matches
    end,

    NotifyPlayer = function(source, message, notifyType)
        TriggerClientEvent('esx:showNotification', source, message, notifyType)
    end,

    GetAllJobs = function()
        local jobs = {}
        for name, job in pairs(getESX().GetJobs()) do
            jobs[#jobs + 1] = { name = name, label = job.label }
        end
        return jobs
    end,

    IsFrameworkReady = function()
        return GetResourceState('es_extended') == 'started'
    end,
}
