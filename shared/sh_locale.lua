Locales = {}

function _L(key, ...)
    local locale = Settings and Settings.locale or "en"

    if not Locales[locale] then
        return "[missing locale: " .. locale .. "]"
    end

    local current = Locales[locale]
    for part in string.gmatch(key, "([^.]+)") do
        current = current[part]
        if not current then
            return "[missing key: " .. key .. "]"
        end
    end

    if type(current) ~= "string" then
        return "[invalid value: " .. key .. "]"
    end

    return string.format(current, ...)
end
