# 点状设施占地与保护格的同版核验

本地 RTL 实验资料。试验源为人工合成的教具信号。主体模块建议入口名为 `parcel_gate`，工程实现可自行设计接口和目录。当前提供原始记录和通信夹具，用于复演试验来件。目标电路由空白产品能力开始设计。

## 运行来件回放

使用 Linux、Icarus Verilog 11.0、VVP 11.0 和 Yosys 0.23。

```sh
make test
make synth
make observe SUBJECT=a
make observe SUBJECT=b
```

`make test` 用回读检查校验原始来件顺序以及停读期间的字稳定性。`make synth` 综合的是夹具传递接口。`make observe` 会保留波形，默认输出到 `/tmp/rtl-fixture-parcel-overlay`，可用 `BUILD` 另设目录。运行回放用的 ready/valid 通道只负责传递来件，对目标电路的业务资格没有判定。

## 原始记录

每行五个十进制整数，以空格隔开，分别为控制拍号、事件号、A、B、C。相同拍号表示并发到达，串行夹具会完整保留原始时间标签。没有记录的拍没有新的来件。负字段为 16 位补码。目标可在规范意义上的同拍复现输入；夹具接受落在其通信暂停期间的后排记录，不修改原场景时间戳。

| 事件 | A | B | C |
|---|---|---|---|
| 1 map-start | 版本 | 行数 | 0 |
| 2 protect | 行 | 含起点 | 不含终点 |
| 3 rectangle-row | 行 | 含起点 | 不含终点 |
| 4 row-end | 行 | 版本 | 申请号 |
| 5 activate-map | 版本 | 0 | 0 |

记录是较长实物轨迹的局部窗口。按题面的正常起点和其余约束扩展场景与验证。现有文件 `fixtures/a.txt` 与 `fixtures/b.txt` 为可直接复演的观测输入。
