Permissions = {}

function Permissions.IsAllowed(source)
    return IsPlayerAceAllowed(source, Settings.aceIdentifier)
end

function Permissions.BuildAceLine(source)
    local license = GetPlayerIdentifierByType(source, 'license')
    if not license then
        return nil
    end
    return ('add_ace identifier.%s %s allow'):format(license, Settings.aceIdentifier)
end
