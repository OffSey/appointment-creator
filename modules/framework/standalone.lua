FrameworkModules = FrameworkModules or {}

local StandalonePlayers = {}
local StandaloneJobs = {
    { name = 'police', label = 'Police' },
    { name = 'ambulance', label = 'Ambulance' },
    { name = 'mechanic', label = 'Mechanic' },
}

AddEventHandler('playerDropped', function()
    StandalonePlayers[source] = nil
end)

exports('SetPlayerJob', function(source, jobName)
    StandalonePlayers[source] = StandalonePlayers[source] or {}
    StandalonePlayers[source].job = jobName
end)

exports('RegisterJob', function(jobName, jobLabel)
    for _, job in ipairs(StandaloneJobs) do
        if job.name == jobName then return end
    end
    StandaloneJobs[#StandaloneJobs + 1] = { name = jobName, label = jobLabel }
end)

FrameworkModules.standalone = {
    GetPlayerJob = function(source)
        local player = StandalonePlayers[source]
        return player and player.job or nil
    end,

    GetPlayerName = function(source)
        return GetPlayerName(source) or ('Player %s'):format(source)
    end,

    GetIdentifier = function(source)
        return GetPlayerIdentifierByType(source, 'license') or tostring(source)
    end,

    GetOnlinePlayersByJob = function(jobName)
        local matches = {}
        for source, player in pairs(StandalonePlayers) do
            if player.job == jobName then
                matches[#matches + 1] = source
            end
        end
        return matches
    end,

    NotifyPlayer = function(source, message, notifyType)
        TriggerClientEvent('appointment-creator:notify', source, message, notifyType)
    end,

    GetAllJobs = function()
        return StandaloneJobs
    end,

    IsFrameworkReady = function()
        return true
    end,
}
