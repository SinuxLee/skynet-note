# SKYNET DEMO

## debug_console
- 借助 rlwrap 实现 debug_console 的 readline 功能。
``` shell
    yum -y install readline-devel

    cd /tmp && wget https://github.com/hanslub42/rlwrap/releases/download/0.46.1/rlwrap-0.46.1.tar.gz
    tar -zxf rlwrap-0.46.1.tar.gz && cd rlwrap-0.46.1
    ./configure
    make && make install

    rlwrap nc localhost 8000
```
- 通过 HTTP 调用
``` shell
    curl --http0.9 --noproxy "*" 'http://127.0.0.1:8000/list'
```

## 可集成的库
- cjson 参考 redis
- msgpack 参考 redis
- llhttp
- sprotodump 将 sproto 转成其它语言代码

## 服务间调用
- 同节点内，skynet.send 或 skynet.call。send 是非阻塞调用；call 是阻塞调用。
- 不同节点间，cluster.send 或 cluster.call

## gate 流程
main -> watchdog -> agent -> gate

## login 流程
main -> logind&gated -> msgagent -> gated -> logind

## 单服 (不可水平扩展)
- agentmgr 记录每个 agent 所在节点，处理顶号
- master
- gm

## 多服 (支持水平扩展)
gateway、login、agent 最好在同一节点，提升性能。
- gateway
- login
- agent 处理单机操作：升级、买装备
- scene/room  gameplay 核心逻辑
