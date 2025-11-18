local skynet = require "skynet"
local socket = require "skynet.socket"
local httpd = require "http.httpd"
local sockethelper = require "http.sockethelper"
local urllib = require "http.url"
local log = require 'log'
local delegate = require 'delegate'
local cjson = require 'cjson'

local unpack = table.unpack
local SSLCTX_SERVER = nil

local protocol, proxyid = ...
protocol = protocol or "http"
proxyid = tonumber(proxyid) or -1

local db_cli = delegate.new('db')

local function response(id, write, ...)
    local ok, err = httpd.write_response(write, ...)
    if not ok then
        -- if err == sockethelper.socket_error , that means socket closed.
        log.error("fd = %d, %s", id, err)
    end
end

local function gen_interface(protocol, fd)
    if protocol == "http" then
        return {
            init = nil,
            close = nil,
            read = sockethelper.readfunc(fd),
            write = sockethelper.writefunc(fd),
        }
    elseif protocol == "https" then
        local tls = require "http.tlshelper"
        if not SSLCTX_SERVER then
            SSLCTX_SERVER = tls.newctx()
            -- gen cert and key
            -- openssl req -x509 -newkey rsa:2048 -days 3650 -nodes -keyout server-key.pem -out server-cert.pem
            local certfile = skynet.getenv("certfile") or "./server-cert.pem"
            local keyfile = skynet.getenv("keyfile") or "./server-key.pem"
            log.info(certfile, keyfile)
            SSLCTX_SERVER:set_cert(certfile, keyfile)
        end
        local tls_ctx = tls.newtls("server", SSLCTX_SERVER)
        return {
            init = tls.init_responsefunc(fd, tls_ctx),
            close = tls.closefunc(tls_ctx),
            read = tls.readfunc(fd, tls_ctx),
            write = tls.writefunc(fd, tls_ctx),
        }
    else
        log.error("Invalid protocol: %s", protocol)
    end
end

local function split(str, delimiter)
    local result = {}
    for part in string.gmatch(str, "[^" .. delimiter .. "]+") do
        table.insert(result, part)
    end
    return result
end

local function dispatch(_, _, id)
    socket.start(id)
    local interface = gen_interface(protocol, id)
    if interface.init then
        interface.init()
    end

    while true do
        -- limit request body size to 8192 (you can pass nil to unlimit)
        local code, url, method, header, body = httpd.read_request(interface.read, 8192)
        if not code then
            if url ~= sockethelper.socket_error then
                log.error(url)
            end
            break
        end

        if code ~= 200 then
            response(id, interface.write, code)
            break
        end

        local path, query = urllib.parse(url)
        -- local data = cjson.encode({ header, method, path, query, body })
        local result = split(path, '/')
        local rsp = db_cli[result[1]](unpack(result, 2))
        response(id, interface.write, code, rsp)

        local connetion = (header and header['connection']) or 'close'
        if connetion:lower() ~= 'keep-alive' then
            break
        end
    end

    socket.close(id)
    if interface.close then
        interface.close()
    end
end

skynet.start(function()
    skynet.dispatch("lua", dispatch)
end)
