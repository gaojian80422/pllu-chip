package pllu

import spinal.core._

/** 硬件 top-k 优先队列 (插入排序实现)
  *
  * 内部维护升序排列的寄存器数组（最多8条目），entries(0) 是最小值。
  *
  * 操作:
  *   - reset_k: 清空队列，设置 k 值（1~8）
  *   - push:    将 (value, index) 插入正确位置（插入排序），full 时忽略
  *   - pop:     弹出 entries(0)（最小值），其余条目前移
  *
  * FP16 比较简化为 16-bit 无符号比较（正数场景足够）。
  */
case class PriorityQueue(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val push        = in  Bool()
    val pop         = in  Bool()
    val reset_k     = in  Bool()
    val push_value  = in  Bits(16 bits)
    val push_index  = in  Bits(16 bits)
    val k           = in  UInt(3 bits)   // 1-8，3-bit 可表示 0-7，硬件用 k-1 还是 k 原值均可
    val pop_value   = out Bits(16 bits)
    val pop_index   = out Bits(16 bits)
    val empty       = out Bool()
    val full        = out Bool()
    val done        = out Bool()
  }

  val MAX_ENTRIES = 8

  // 条目寄存器：value + index
  val entryValues = Vec(Reg(Bits(16 bits)) init B(0), MAX_ENTRIES)
  val entryIndices = Vec(Reg(Bits(16 bits)) init B(0), MAX_ENTRIES)

  // 当前条目数与 k 值
  val count = Reg(UInt(4 bits)) init 0  // 0-8
  val kReg  = Reg(UInt(4 bits)) init 8  // 有效范围 1-8

  // 输出连接
  io.pop_value  := entryValues(0)
  io.pop_index  := entryIndices(0)
  io.empty      := (count === 0)
  io.full       := (count >= kReg)
  io.done       := True  // 单周期操作，always done

  // 主状态机
  when (io.reset_k) {
    // reset：清空并设置 k
    count := 0
    // k 输入 3-bit：0=1, 1=2, ..., 7=8；也可直接存储
    // 这里 io.k 表示实际 k 值（1-8），用 4-bit 寄存器存储
    kReg := io.k.resize(4) + 1  // io.k 取值 0-7 代表 1-8
    for (i <- 0 until MAX_ENTRIES) {
      entryValues(i)  := B(0, 16 bits)
      entryIndices(i) := B(0, 16 bits)
    }
  } .elsewhen (io.push && !io.full) {
    // push：插入排序，找到正确位置后插入
    // 遍历所有可能的插入位置 (0 到 count)
    // 从最后一个有效位置向前比较，后移大于 push_value 的条目

    val newVal = io.push_value
    val newIdx = io.push_index

    // 使用组合逻辑计算插入位置
    // insert_pos: 第一个 entryValues(i) > newVal 的位置
    // 用流水线方式：从后往前移动

    // 先算出每个槽位是否需要右移（即 entryValues(i) > newVal 且 i < count）
    val shouldShift = Vec(Bool(), MAX_ENTRIES)
    for (i <- 0 until MAX_ENTRIES) {
      shouldShift(i) := (i < count) && Fp16Ops.fp16_gt(entryValues(i), newVal)
    }

    // 计算插入位置：第一个 shouldShift 为 True 的位置
    // 如果没有需要移动的，插入到 count 位置
    val insertPos = UInt(4 bits)
    insertPos := count  // 默认插入末尾

    // 从高到低扫描，找到最小的 shouldShift=True 的位置
    for (i <- (MAX_ENTRIES - 1) downto 0) {
      when (shouldShift(i)) {
        insertPos := i
      }
    }

    // 执行移动和插入
    for (i <- (MAX_ENTRIES - 1) downto 1) {
      when (i > insertPos && i <= count) {
        entryValues(i)  := entryValues(i - 1)
        entryIndices(i) := entryIndices(i - 1)
      }
    }

    // 写入新条目
    for (i <- 0 until MAX_ENTRIES) {
      when (insertPos === i) {
        entryValues(i)  := newVal
        entryIndices(i) := newIdx
      }
    }

    count := count + 1

  } .elsewhen (io.pop && !io.empty) {
    // pop：弹出 entries(0)（最小值），其余前移
    for (i <- 0 until MAX_ENTRIES - 1) {
      entryValues(i)  := entryValues(i + 1)
      entryIndices(i) := entryIndices(i + 1)
    }
    entryValues(MAX_ENTRIES - 1)  := B(0, 16 bits)
    entryIndices(MAX_ENTRIES - 1) := B(0, 16 bits)
    count := count - 1
  }
}
