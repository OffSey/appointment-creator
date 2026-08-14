local VERSION_URL = 'https://raw.githubusercontent.com/OffSey/OffSey_AssetsVersions/master/appointment-creator.txt'
local DOWNLOAD_URL = 'https://github.com/OffSey/appointment-creator'

local function parseVersion(s)
    if not s then return nil end
    local maj, min, pat = s:match('(%d+)%.(%d+)%.?(%d*)')
    if not maj or not min then return nil end
    if pat == '' then pat = '0' end
    return tonumber(maj), tonumber(min), tonumber(pat)
end

local function tupleCompare(a1, a2, a3, b1, b2, b3)
    if a1 ~= b1 then return (a1 < b1) and -1 or 1 end
    if a2 ~= b2 then return (a2 < b2) and -1 or 1 end
    if a3 ~= b3 then return (a3 < b3) and -1 or 1 end
    return 0
end

local function checkVersion()
    local resource = GetCurrentResourceName()
    local currentVersionRaw = GetResourceMetadata(resource, 'version', 0)
    local cMaj, cMin, cPat = parseVersion(currentVersionRaw)

    if not cMaj then
        Error(("Unable to determine current resource version for '%s' (got '%s')"):format(resource, tostring(currentVersionRaw)))
        return
    end

    local currentVersion = ('%d.%d.%d'):format(cMaj, cMin, cPat)

    PerformHttpRequest(VERSION_URL, function(errorCode, result, _)
        if errorCode ~= 200 then
            Error(('Version check failed, Error: %s'):format(errorCode))
            return
        end

        local response = json.decode(result)
        local latestRaw = response and response.version
        local lMaj, lMin, lPat = parseVersion(latestRaw)

        if not lMaj then
            Error(("Invalid latest version in response: '%s'"):format(tostring(latestRaw)))
            return
        end

        local latestVersion = ('%d.%d.%d'):format(lMaj, lMin, lPat)
        local cmp = tupleCompare(cMaj, cMin, cPat, lMaj, lMin, lPat)

        if cmp < 0 then
            local symbols = '^9' .. string.rep('=', 26 + #'appointment-creator') .. '^0'
            print(symbols)
            print(('New update available! ^0\nCurrent Version: ^1%s^0.\nNew Version: ^2%s^0.\nNote of changes:\n^5%s^0.'):format(currentVersion, latestVersion, response.news or '-'))
            print(('Download it now from %s'):format(DOWNLOAD_URL))
            print(symbols)
        elseif cmp == 0 then
            Info('You are using the latest version!')
        else
            Warn('You are using a version that is more recent than github!')
        end
    end, 'GET')
end

CreateThread(checkVersion)
