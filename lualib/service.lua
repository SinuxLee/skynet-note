local skynet = require "skynet"
local cluster = require "skynet.cluster"
local log = require 'log'

-- 封装服务类
local M = {
    name = "",    -- 服务名
    id = 0,       -- 服务id
    exit = nil,   -- 退出
    init = nil,   -- 初始化
    handler = {}, -- 消息响应函数表
}

-- 输出堆栈
local function tracback(err)
    log.error('%s', tostring(err))
end

function M.call(node, srv, ...)
    local mynode = skynet.getenv("node")
    if node == mynode then
        return skynet.call(srv, "lua", ...)
    else
        return cluster.call(node, srv, ...)
    end
end

function M.send(node, srv, ...)
    local mynode = skynet.getenv("node")
    if node == mynode then
        return skynet.send(srv, "lua", ...)
    else
        return cluster.send(node, srv, ...)
    end
end

-- 消息分发
local dispatch = function(session, address, cmd, ...)
    -- 从 handler 表中查找是否存在消息的响应函数
    local func = M.handler[cmd]
    if not func then
        skynet.ret('')
        return
    end

    -- 调用响应函数
    local ret = table.pack(xpcall(func, tracback, address, ...))
    local isok = ret[1]

    if not isok then
        skynet.ret('')
        return
    end

    skynet.retpack(table.unpack(ret, 2))
end

-- 初始化
local function entry()
    log.info('init %s, id=%d', M.name, M.id)
    skynet.dispatch("lua", dispatch)
    if M.init then
        M.init()
    end
end

-- 启动服务
function M.start(name, id, ...)
    M.name = name
    M.id = tonumber(id)
    skynet.start(entry)
end

return M
