FrameworkModules = FrameworkModules or {}

local QBCore = nil

local function getQBCore()
    if QBCore then return QBCore end
    QBCore = exports['qb-core']:GetCoreObject()
    return QBCore
end

FrameworkModules.qb = {
    GetPlayerJob = function(source)
        local Player = getQBCore().Functions.GetPlayer(source)
        if not Player then return nil end
        return Player.PlayerData.job.name
    end,

    GetPlayerName = function(source)
        local Player = getQBCore().Functions.GetPlayer(source)
        if not Player then return ('Player %s'):format(source) end
        local charinfo = Player.PlayerData.charinfo
        return ('%s %s'):format(charinfo.firstname, charinfo.lastname)
    end,

    GetIdentifier = function(source)
        local Player = getQBCore().Functions.GetPlayer(source)
        if not Player then return GetPlayerIdentifierByType(source, 'license') end
        return Player.PlayerData.citizenid
    end,

    GetOnlinePlayersByJob = function(jobName)
        local matches = {}
        local players = getQBCore().Functions.GetPlayers()
        for _, playerId in ipairs(players) do
            local Player = getQBCore().Functions.GetPlayer(playerId)
            if Player and Player.PlayerData.job.name == jobName then
                matches[#matches + 1] = playerId
            end
        end
        return matches
    end,

    NotifyPlayer = function(source, message, notifyType)
        TriggerClientEvent('QBCore:Notify', source, message, notifyType)
    end,

    GetAllJobs = function()
        local jobs = {}
        for name, job in pairs(getQBCore().Shared.Jobs) do
            jobs[#jobs + 1] = { name = name, label = job.label }
        end
        return jobs
    end,

    IsFrameworkReady = function()
        return GetResourceState('qb-core') == 'started'
    end,
}
