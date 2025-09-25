local skynet = require "skynet"

skynet.start(function()
    local ping1 = skynet.newservice('ping')
    local ping2 = skynet.newservice('ping')

    skynet.call(ping1, 'lua', 'ping', ping2)
end)
