local skynet = require 'skynet'
local log    = require 'log'

local CMD    = {}

function CMD.ping(from)
    log.info('ping from %d', from)
    skynet.timeout(100, function()
        skynet.call(from, 'lua', 'ping', skynet.self())
    end)
    return 'OK'
end

function CMD.start(to)
    skynet.call(to, 'lua', 'ping', skynet.self())
end

local function dispatch(_, _, cmd, ...)
    local f = assert(CMD[cmd])
    skynet.retpack(f(...))
end

skynet.start(function()
    skynet.dispatch('lua', dispatch)
end)
