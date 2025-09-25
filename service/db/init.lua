local skynet = require 'skynet'
require "skynet.manager"
local log = require 'log'
local cjson = require 'cjson'
local redis = require "skynet.db.redis"

local rdb = nil
local CMD = {}

function CMD.get(key)
  return rdb:get(key)
end

function CMD.set(key, value)
  return rdb:set(key,value)
end

local function dispatch(_, _, cmd, ...)
  cmd = cmd:lower()
  local f = CMD[cmd]

  if not f then
    log.errror('Unknown command %s', tostring(cmd))
    return
  end

  skynet.ret(skynet.pack(f(...)))
end

skynet.start(function()
  local conf = skynet.getenv('redis')
	log.info('redis conf %s',conf:gsub('[%s\n]', ''))

  rdb = redis.connect(cjson.decode(conf))
  skynet.dispatch('lua', dispatch)
  skynet.register(string.upper(SERVICE_NAME))
end)
