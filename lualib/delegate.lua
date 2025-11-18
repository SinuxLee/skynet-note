local skynet        = require 'skynet'
local service_field = 'service'
local _M            = { service = '' }

setmetatable(_M, {
    __index = function(t, method)
        local service = rawget(t, service_field)
        local f = function(...)
            return skynet.call(service, 'lua', method, ...)
        end
        t[method] = f
        return f
    end
})

function _M.new(name)
    rawset(_M, service_field, name:upper())
    return setmetatable({}, { __index = _M })
end

return _M
