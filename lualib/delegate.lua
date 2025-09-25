local skynet        = require 'skynet'
local setmetatable  = setmetatable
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

local mt = {
    __index = _M
}

function _M:new(name)
    rawset(_M, service_field, name:upper())
    return setmetatable({}, mt)
end

return _M
