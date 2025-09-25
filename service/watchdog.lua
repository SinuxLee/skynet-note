local skynet = require "skynet"
local log = require 'log'

local port, maxclient, nodelay = ...
port = tonumber(port) or 8888
maxclient = tonumber(maxclient) or 64
nodelay = (nodelay == "true")

local CMD = {}
local SOCKET = {}
local gate
local agent = {}

function SOCKET.open(fd, addr)
	log.info("New client from : %s", addr)
	agent[fd] = skynet.newservice("agent")
	skynet.call(agent[fd], "lua", "start", { gate = gate, client = fd, watchdog = skynet.self() })
end

local function close_agent(fd)
	local a = agent[fd]
	agent[fd] = nil
	if a then
		skynet.call(gate, "lua", "kick", fd)
		-- disconnect never return
		skynet.send(a, "lua", "disconnect")
	end
end

function SOCKET.close(fd)
	log.info("socket close %d", fd)
	close_agent(fd)
end

function SOCKET.error(fd, msg)
	log.error("socket error %d %s", fd, msg)
	close_agent(fd)
end

function SOCKET.warning(fd, size)
	-- size K bytes havn't send out in fd
	log.warning("socket warning %d %d", fd, size)
end

function SOCKET.data(fd, msg)
end

function CMD.start(conf)
	return skynet.call(gate, "lua", "open", conf)
end

function CMD.close(fd)
	close_agent(fd)
end

skynet.start(function()
	skynet.dispatch("lua", function(_, _, cmd, subcmd, ...)
		if cmd == "socket" then
			local f = SOCKET[subcmd]
			f(...)
			-- socket api don't need return
		else
			local f = assert(CMD[cmd])
			skynet.ret(skynet.pack(f(subcmd, ...)))
		end
	end)

	gate = skynet.newservice("gate")

	-- delay to call start function
	local current_service = skynet.self()
	skynet.timeout(10, function()
		local addr, port = skynet.call(current_service, "lua", "start", {
			port = port,
			maxclient = maxclient,
			nodelay = nodelay
		})
		log.info("Watchdog listen on  %s:%d", addr, port)
	end)
end)
