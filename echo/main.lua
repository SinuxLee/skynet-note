local skynet = require "skynet"
local socket = require "skynet.socket"
local log = require 'log'

local port = 8888

local function echo()
    local fd = socket.open('127.0.0.1', port)
    assert(fd, 'bad client fd')

    while true do
        socket.write(fd, 'hello')

        local data = socket.read(fd)
        if data == nil then
            socket.close(fd)
            break
        end

        log.info("clinet side %d recv %s", fd, data)
        skynet.sleep(200)
    end
end

---@param fd number
---@param addr string
local function accpet(fd, addr)
    --启用连接
    log.info("%d connected addr: %s", fd, addr)
    socket.start(fd)

    --消息处理
    while true do
        local readdata = socket.read(fd)
        --正常接收
        if readdata == nil then
            log.info("%d close ", fd)
            socket.close(fd)
            break
        end

        log.info("server side %d recv %s", fd, readdata)
        socket.write(fd, readdata .. ' heihei')
    end
end

skynet.start(function()
    local listenfd = socket.listen("0.0.0.0", port)
    socket.start(listenfd, accpet)

    skynet.fork(echo)
end)
