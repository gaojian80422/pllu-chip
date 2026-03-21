# L2直接访问：2条新ISA指令 + PlluL2Bridge

> 日期: 2026-03-21 | 状态: 已批准

## 概述

为PLLU添加L2 SRAM直接访问能力。新增L2_LOAD_V/L2_STORE_V两条ISA指令（128-bit向量粒度），通过PlluL2Bridge仲裁器让N个PLLU共享L2的plluPort。解决L2 plluPort tie-off的P2问题，支持MoE的低延迟dispatch/combine数据流。

## 关键决策

| 决策 | 选择 | 理由 |
|------|------|------|
| 触发机制 | 新ISA指令 | 正规设计，不是拼凑修补 |
| 数据粒度 | 128-bit向量 | MoE搬运hidden state向量，标量L2访问无实际场景 |
| 地址编码 | R[src1]×16 + sext(imm)×16 | 与LOAD_L1_V/DMA_REQ地址格式一致 |
| 仲裁策略 | Round-robin | 与DmaRequestArbiter一致，已验证 |
| Opcode | 0x06/0x07 | 数据移动类别(0x00-0x07)，紧跟MOVE(0x05) |

## 新ISA指令

### 指令编码

```
opcode  助记符              语义
000110  L2_LOAD_V  dst,src1,imm   L1[R[dst]×16] ← L2[(R[src1]+sext(imm))×16]
                                  从L2读128-bit写入L1，Sequencer stall等完成
000111  L2_STORE_V src2,src1,imm  L2[(R[src1]+sext(imm))×16] ← L1[R[src2]×16]
                                  从L1读128-bit写入L2，Sequencer stall等完成
```

### 地址计算

- L1地址: R[dst]×16 或 R[src2]×16（与LOAD_L1_V一致，16字节对齐）
- L2地址: (R[src1] + sign_extend_14(imm)) × 16
  - 16-bit寄存器 × 16 = 20-bit = 1MB范围
  - ASIC 8MB: 通过DMA基地址寄存器偏移（微程序预设R[src1]高位）
  - sim/fpga: 256KB，20-bit足够

### Sequencer行为

1. Decode检测到L2_LOAD_V/L2_STORE_V
2. 计算L1地址和L2地址
3. 发出L2请求信号（req/wr/addr/wrData）
4. 进入stall状态（stallWait=5），等待L2 done信号
5. L2_LOAD_V: done后将L2返回的128-bit数据写入L1
6. L2_STORE_V: 先从L1读128-bit数据，再发送到L2

## 数据路径

```
Sequencer
  ↓ L2Interface (req/wr/addr/wrData → rdData/grant/done)
PlluUnit
  ↓ io.l2Req/l2Wr/l2Addr(23 bits)/l2WrData(128 bits)
  ↑ io.l2RdData(128 bits)/l2Grant/l2Done
PlluCluster
  ↓ io.l2Ports: Vec(L2Port, N) 透传
PlluL2Bridge (round-robin仲裁)
  ↓ 单一L2 plluPort
L2Sram.plluReq/plluWr/plluAddr/plluWrData/plluRdData/plluGrant
```

## 新模块：PlluL2Bridge

Round-robin仲裁器，N个PLLU共享1个L2 plluPort。

```scala
PlluL2Bridge(numPllus: Int)
  IO:
    // N个PLLU输入
    plluReq:    Vec(Bool, N)
    plluWr:     Vec(Bool, N)
    plluAddr:   Vec(UInt(23 bits), N)
    plluWrData: Vec(Bits(128 bits), N)
    plluRdData: out Vec(Bits(128 bits), N)  // 路由回正确PLLU
    plluGrant:  out Vec(Bool, N)            // 路由回正确PLLU
    // 单一L2端口输出
    l2Req/l2Wr/l2Addr/l2WrData → L2Sram.plluPort
    l2RdData/l2Grant ← L2Sram.plluPort
```

仲裁逻辑：复用DmaRequestArbiter的round-robin模式（从rrPtr开始找第一个有请求的PLLU）。grant和rdData路由回发起请求的PLLU。约80行Scala。

## 模块修改清单

### SeqDecode.scala
- 添加 `isL2LoadV` 和 `isL2StoreV` decode输出
- opcode 0x06 → isL2LoadV=True
- opcode 0x07 → isL2StoreV=True

### SeqInterfaces.scala
- 添加 `L2Interface` Bundle:
```scala
case class L2Interface() extends Bundle with IMasterSlave {
  val req    = Bool()
  val wr     = Bool()
  val addr   = UInt(23 bits)
  val wrData = Bits(128 bits)
  val rdData = Bits(128 bits)
  val done   = Bool()

  override def asMaster(): Unit = {
    out(req, wr, addr, wrData)
    in(rdData, done)
  }
}
```

### Sequencer.scala
- 添加 `io.l2 = L2Interface()` 到IO bundle
- 默认值区域添加L2默认值
- execute阶段添加L2_LOAD_V/L2_STORE_V处理:
  - L2_LOAD_V: l2.req=True, l2.wr=False, l2.addr=计算值, stallWait=5
  - L2_STORE_V: l2.req=True, l2.wr=True, l2.addr=计算值, l2.wrData=从L1读, stallWait=5
- stall退出逻辑添加: is(5) { when(io.l2.done) { stallWait := 0 } }
- L2_LOAD_V stall释放时: 将l2.rdData写入L1

### PlluUnit.scala
- 添加L2端口IO (l2Req/l2Wr/l2Addr/l2WrData/l2RdData/l2Grant)
- 连接Sequencer L2Interface → 外部IO
- L2_LOAD_V的L1写入: stall释放时通过L1 seq端口写入128-bit数据

### PlluCluster.scala
- 添加 `io.l2Ports` Vec透传（类似现有dma端口透传模式）

### PlluTileTop.scala
- 例化PlluL2Bridge
- 连接PlluCluster.l2Ports → PlluL2Bridge → L2Sram.plluPort
- 移除plluPort的tie-off代码

### sim/isa.py
- 添加Opcode.L2_LOAD_V = 0x06 和 Opcode.L2_STORE_V = 0x07
- 添加对应的encode/decode支持

## 文档更新

### docs/hardware_spec.md
- §3.2指令编码表: 在MOVE(0x05)后添加L2_LOAD_V(0x06)和L2_STORE_V(0x07)
- §2顶层模块层次: pllu_unit下添加l2_port描述
- §4模块接口: PlluUnit添加L2端口接口描述
- 更新指令总数40→42

### docs/dev_guide.md
- 更新ISA指令数40→42
- Step 1验收标准更新

### CLAUDE.md
- 更新ISA指令数40→42

## cocotb测试

### test_sequencer.py (+2)
- test_l2_load_v_stalls: L2_LOAD_V指令stall直到l2.done
- test_l2_store_v_stalls: L2_STORE_V指令stall直到l2.done

### test_pllu_l2_bridge.py (新建, +3)
- test_single_request: 单PLLU L2请求正常完成
- test_round_robin: 多PLLU同时请求round-robin公平
- test_grant_routing: grant和rdData正确路由回发起PLLU

### test_pllu_unit.py (+2)
- test_l2_load_v_integrated: L2_LOAD_V微程序，注入l2RdData，验证stall释放
- test_l2_store_v_integrated: L2_STORE_V微程序，验证l2Req/l2WrData输出

### sim/test/test_isa.py (+2)
- test_l2_load_v_encode_decode: L2_LOAD_V编解码往返
- test_l2_store_v_encode_decode: L2_STORE_V编解码往返

## 交付物

| 文件 | 类型 | 变更 |
|------|------|------|
| PlluL2Bridge.scala | 新建 | ~80行 |
| SeqDecode.scala | 修改 | +2 decode输出 |
| SeqInterfaces.scala | 修改 | +L2Interface Bundle |
| Sequencer.scala | 修改 | +L2指令execute+stall |
| PlluUnit.scala | 修改 | +L2端口IO+连线 |
| PlluCluster.scala | 修改 | +L2 Vec透传 |
| PlluTileTop.scala | 修改 | +PlluL2Bridge+L2连线 |
| GenerateVerilog.scala | 修改 | +PlluL2Bridge生成 |
| sim/isa.py | 修改 | +2 opcode |
| hardware_spec.md | 修改 | +2指令+接口描述 |
| dev_guide.md | 修改 | 指令数更新 |
| CLAUDE.md | 修改 | 指令数更新 |
| test_pllu_l2_bridge.py | 新建 | 3个测试 |
| test_sequencer.py | 修改 | +2个测试 |
| test_pllu_unit.py | 修改 | +2个测试 |
| test_isa.py | 修改 | +2个测试 |

## 验收标准

- 42条ISA指令编解码往返一致
- PlluL2Bridge 3个cocotb测试PASS
- Sequencer L2 stall测试PASS
- PlluUnit L2集成测试PASS
- 全量cocotb回归PASS（含Sub1-Sub5所有测试）
- hardware_spec/dev_guide/CLAUDE.md文档更新完成
