---@diagnostic disable: lowercase-global

-- 服务加载配置
root = "/Users/centurygame/work/c/skynet/" -- 自定义变量
lualoader = root .. "lualib/loader.lua"    -- lua 服务加载器

-- 模块查找路径
lua_cpath = root .. "luaclib/?.so"                                 -- C 模块的查找路径
lua_path = root .. "lualib/?.lua;" .. root .. "lualib/?/init.lua;" -- lua 模块查找路径

-- 服务查找路径
cpath = root .. "cservice/?.so"       -- C 服务的查找路径
luaservice = root .. "service/?.lua;" -- lua 服务的查找路径

-- 引导相关配置
logger = "log"                -- 日志服务的文件名
logservice = "snlua"          -- 服务的类型， snlua 表示 Lua 服务
logfile = "skynet.log"        -- 日志文件
loglevel = 2                  -- 日志等级 1-debug; 2-info; 3-warn; 4-error

bootstrap = "snlua bootstrap" -- 用来启动用户服务
start = "server/main"         -- 入口服务

-- 框架核心配置
thread = 4 -- 线程数量
harbor = 0 -- 0 表示 skynet 工作在单节点下

-------- 项目配置 --------
app = "/Users/centurygame/work/c/game/"
lua_path = lua_path .. app .. "lualib/?.lua;" .. app .. "lualib/?/init.lua;"
luaservice = luaservice .. app .. "?.lua;" .. app .. "?/init.lua;"
luaservice = luaservice .. app .. "service/?.lua;" .. app .. "service/?/init.lua;"
snax = app .. "?.lua;"
preload = "lualib/preload.lua"

services = [[{
    "debug_console": [8000],
    "console": [],
    "protoloader": [],
    "db": [],
    "web": [9000, 4],
    "watchdog": [8888, 4, "true"]
}]]

redis = [[{
    "host": "127.0.0.1",
    "port": 6666,
    "db":0
}]]
