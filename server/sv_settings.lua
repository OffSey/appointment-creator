Settings = {}

local RESOURCE_NAME = GetCurrentResourceName()
local SETTINGS_FILE = 'settings.json'
local subscribers = {}

local function deepCopy(value)
    if type(value) ~= 'table' then return value end
    local copy = {}
    for k, v in pairs(value) do
        copy[k] = deepCopy(v)
    end
    return copy
end

local function loadDefaultSettings()
    local raw = LoadResourceFile(RESOURCE_NAME, 'config/default_settings.json')
    if not raw then
        Error('appointment-creator: missing config/default_settings.json')
        return {}
    end
    return json.decode(raw)
end

local function detectFramework()
    if GetResourceState('es_extended') == 'started' then
        return AppointmentCreator.Frameworks.ESX
    elseif GetResourceState('qb-core') == 'started' then
        return AppointmentCreator.Frameworks.QB
    end
    return AppointmentCreator.Frameworks.Standalone
end

local function mergeMissingKeys(target, defaults)
    for key, value in pairs(defaults) do
        if target[key] == nil then
            target[key] = deepCopy(value)
        elseif type(value) == 'table' and type(target[key]) == 'table' and value[1] == nil then
            mergeMissingKeys(target[key], value)
        end
    end
    return target
end

local function persist(data)
    SaveResourceFile(RESOURCE_NAME, SETTINGS_FILE, json.encode(data, { indent = true }), -1)
end

function Settings.Load()
    local defaults = loadDefaultSettings()
    local raw = LoadResourceFile(RESOURCE_NAME, SETTINGS_FILE)
    local data

    if raw then
        local ok, decoded = pcall(json.decode, raw)
        if ok and type(decoded) == 'table' then
            data = mergeMissingKeys(decoded, defaults)
        else
            Error('appointment-creator: settings.json is corrupted, regenerating from defaults')
            data = deepCopy(defaults)
        end
    else
        data = deepCopy(defaults)
        data.framework = detectFramework()
        Info(('appointment-creator: no settings.json found, detected framework "%s"'):format(data.framework))
        persist(data)
    end

    for k, v in pairs(data) do
        Settings[k] = v
    end

    Info('appointment-creator: settings loaded')
end

function Settings.GetPublic()
    return {
        framework = Settings.framework,
        target = Settings.target,
        locale = Settings.locale,
        debug = Settings.debug,
        aceIdentifier = Settings.aceIdentifier,
        webhooks = deepCopy(Settings.webhooks),
        notifications = deepCopy(Settings.notifications),
    }
end

function Settings.Subscribe(callback)
    subscribers[#subscribers + 1] = callback
end

local ALLOWED_KEYS = {
    framework = true,
    target = true,
    locale = true,
    debug = true,
    webhooks = true,
    notifications = true,
}

function Settings.Apply(patch)
    for key, value in pairs(patch) do
        if ALLOWED_KEYS[key] then
            if type(value) == 'table' and type(Settings[key]) == 'table' then
                for subKey, subValue in pairs(value) do
                    Settings[key][subKey] = subValue
                end
            else
                Settings[key] = value
            end
        end
    end

    local snapshot = {
        framework = Settings.framework,
        target = Settings.target,
        locale = Settings.locale,
        debug = Settings.debug,
        aceIdentifier = Settings.aceIdentifier,
        webhooks = Settings.webhooks,
        notifications = Settings.notifications,
        points = Settings.points,
        schemaVersion = Settings.schemaVersion,
    }

    persist(snapshot)

    for _, callback in ipairs(subscribers) do
        callback(Settings)
    end

    Debug('appointment-creator: settings applied and persisted')
end

function Settings.PersistPoints()
    persist({
        framework = Settings.framework,
        target = Settings.target,
        locale = Settings.locale,
        debug = Settings.debug,
        aceIdentifier = Settings.aceIdentifier,
        webhooks = Settings.webhooks,
        notifications = Settings.notifications,
        points = Settings.points,
        schemaVersion = Settings.schemaVersion,
    })
end

Settings.Load()
