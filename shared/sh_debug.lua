Debug = function(...)
    if Settings and Settings.debug then
        print('[^5DEBUG^0]',...)
    end
end

Error = function(...)
    print('[^1ERROR^0]^1',...,'^0')
end

Warn = function(...)
    print('[^3WARN^0]', ...,'^0')
end

Info = function(...)
    print('[^2INFO^0]', ...,'^0')
end
