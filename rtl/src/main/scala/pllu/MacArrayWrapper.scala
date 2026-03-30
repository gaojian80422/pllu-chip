package pllu

import spinal.core._

/** MacArray 统一包装器
  *
  * 根据 cfg.macVersion 选择 V1 (单周期) 或 V2 (脉动阵列) 实现。
  * 提供统一的 IO 接口, PlluUnit 只需与此包装器交互。
  */
case class MacArrayWrapper(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start       = in  Bool()
    val mode        = in  UInt(2 bits)    // 00=W4A4, 01=W4A8, 10=FP16
    val accum       = in  Bool()          // 1=续累加, 0=清零
    val output_mode = in  Bool()          // 0=RAW, 1=DEQUANT
    val weights     = in  Bits(256 bits)  // 权重数据
    val activations = in  Bits(128 bits)  // 激活向量
    val scale_data  = in  Bits(128 bits)  // 8xFP16 dequant scale
    val scale_load  = in  Bool()          // 加载 scale 脉冲
    val kCount      = in  UInt(14 bits)   // k 迭代次数 (V2 使用)
    val weightWr    = in  Bool()          // 权重写使能 (V2 使用)
    val weightWrToShadow = in Bool()     // shadow组写使能 (COMPUTE期间预加载)
    val weightWrRow = in  UInt(3 bits)   // 外部预加载行号 (0-7, V2 使用)
    val done        = out Bool()          // 计算完成
    val busy        = out Bool()          // 正在计算
    val result_raw  = out Bits(256 bits)  // 8xINT32 原始累加结果
    val result_fp16 = out Bits(128 bits)  // 8xFP16 dequant 结果
  }

  if (cfg.macVersion == 1) {
    val impl = MacArrayV1(cfg)
    impl.io.start       := io.start
    impl.io.mode        := io.mode
    impl.io.accum       := io.accum
    impl.io.output_mode := io.output_mode
    impl.io.weights     := io.weights
    impl.io.activations := io.activations
    impl.io.scale_data  := io.scale_data
    impl.io.scale_load  := io.scale_load
    impl.io.kCount      := io.kCount
    impl.io.weightWr    := io.weightWr
    impl.io.weightWrToShadow := io.weightWrToShadow
    // V1 没有 weightWrRow，忽略
    io.done        := impl.io.done
    io.busy        := impl.io.busy
    io.result_raw  := impl.io.result_raw
    io.result_fp16 := impl.io.result_fp16
  } else {
    val impl = MacArrayV2(cfg)
    impl.io.start       := io.start
    impl.io.mode        := io.mode
    impl.io.accum       := io.accum
    impl.io.output_mode := io.output_mode
    impl.io.weights     := io.weights
    impl.io.activations := io.activations
    impl.io.scale_data  := io.scale_data
    impl.io.scale_load  := io.scale_load
    impl.io.kCount      := io.kCount
    impl.io.weightWr    := io.weightWr
    impl.io.weightWrToShadow := io.weightWrToShadow
    impl.io.weightWrRow := io.weightWrRow
    io.done        := impl.io.done
    io.busy        := impl.io.busy
    io.result_raw  := impl.io.result_raw
    io.result_fp16 := impl.io.result_fp16
  }
}
