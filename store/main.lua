local skynet = require "skynet"
local mysql = require "skynet.db.mysql"
local log = require 'log'

skynet.start(function()
    --连接数据库
    local db = mysql.connect({
        host = "127.0.0.1",
        port = 3306,
        database = "db_social",
        user = "root",
        password = "Admin123",
        charset = "utf8mb4",
        max_packet_size = 1024 * 1024,
        on_connect = nil
    })

    assert(db, 'bad db obj')

    local _, res = db:query("select * from t_gifting")
    if res.badresult then
        log.warn('%s, errno: %d', res.err, res.errno)
        return
    end

    log.info('res len = %d', #res)
    for i, v in pairs(res) do
        log.info('%d, %d', i, v.from_uid)
    end
end)
