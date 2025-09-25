local skynet = require "skynet"
local socket = require "skynet.socket"
local log = require 'log'

local proxy = {}
local balance = 1
local protocol = "http"

local port, proxy_max = ...
port = port or 8001
proxy_max = proxy_max or 64

local function accpet(id, addr)
	log.debug("%s connected, pass it to agent :%08x", addr, proxy[balance])

	skynet.send(proxy[balance], "lua", id)
	balance = balance + 1
	if balance > #proxy then
		balance = 1
	end
end

local function entry()
	for i = 1, proxy_max do
		proxy[i] = skynet.newservice("proxy", protocol, i)
	end

	local id = socket.listen("0.0.0.0", port)
	socket.start(id, accpet)
	log.info("Listen web port %d protocol:%s", port, protocol)
end

skynet.start(entry)
