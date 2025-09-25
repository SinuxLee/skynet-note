local skynet = require 'skynet'
local log = require 'log'
local cjson = require 'cjson'
local unpack = table.unpack

skynet.start(function()
	local conf = skynet.getenv('services')
	log.info('start process %s', conf:gsub('[%s\n]', ''))

	local services = cjson.decode(conf)
	for name, param in pairs(services) do
		if skynet.getenv "daemon" and name == "console" then
			goto continue
		end

		if skynet.newservice(name, unpack(param)) == nil then
			log.error('failed to create %s service', name)
			break
		end
		skynet.sleep(20) -- waiting for other services to be ready
		::continue::
	end

	skynet.exit()
end)
