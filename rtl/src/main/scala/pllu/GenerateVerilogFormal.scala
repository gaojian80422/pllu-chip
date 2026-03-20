package pllu

import spinal.core._

/** 生成带形式断言的 Verilog/SystemVerilog，用于 SymbiYosys BMC 验证
  *
  * 运行方式:
  *   cd rtl && mkdir -p gen/formal && sbt "runMain pllu.GenerateVerilogFormal"
  *
  * 输出目录: rtl/gen/formal/
  */
object GenerateVerilogFormal extends App {
  val cfg = PlluConfig.sim  // 用小配置加速形式验证

  val formalConfig = SpinalConfig(
    mode = Verilog,
    targetDirectory = "gen/formal",
    defaultClockDomainFrequency = FixedFrequency(500 MHz)
  )

  // Sequencer 子模块
  GenerationFlags.formal {
    formalConfig.generate(SeqLoopStack(cfg))
  }

  GenerationFlags.formal {
    formalConfig.generate(SeqRegFile(cfg))
  }

  GenerationFlags.formal {
    formalConfig.generate(SeqDecode(cfg))
  }

  // Sequencer 顶层 (包含子模块实例)
  GenerationFlags.formal {
    formalConfig.generate(Sequencer(cfg))
  }

  // MsgFifo (包含 cnt <= depth 断言)
  GenerationFlags.formal {
    formalConfig.generate(MsgFifo(dataWidth = 144, depth = 4))
  }
}
