-- This file will execute before every lua service start
local skynet = require "skynet"
local log = require 'log'

log.debug("PRELOAD", ...)
