package pllu

import spinal.core._

/** MeshInterconnect — 纯连线模块
  *
  * 把 numPllus 个 PLLU 的 4 方向消息端口按 meshRows × meshCols 2D网格拓扑对接。
  * 无路由逻辑、无仲裁、无缓冲。
  *
  * 方向编号: North=0, South=1, East=2, West=3
  * 连线规则:
  *   pllu[row][col].south TX → pllu[row+1][col].north RX (及反向)
  *   pllu[row][col].east  TX → pllu[row][col+1].west  RX (及反向)
  * 边界处理: valid=false, ready=true, data=0 (吸收，不死锁，无X态)
  *
  * 赋值策略: 每个信号精确赋值一次
  *   rxValid(id)(d), rxData(id)(d) — 由发送方的 TX 信号驱动
  *   txReady(id)(d) — 由接收方的 rxReady 信号驱动
  * 对于边界节点，由节点自身负责赋边界默认值。
  */
case class MeshInterconnect(cfg: PlluConfig) extends Component {

  val NORTH = 0
  val SOUTH = 1
  val EAST  = 2
  val WEST  = 3

  val io = new Bundle {
    // TX: PLLU → Mesh
    val txValid = in  Vec(Vec(Bool(),           4), cfg.numPllus)
    val txData  = in  Vec(Vec(Bits(144 bits),   4), cfg.numPllus)
    val txReady = out Vec(Vec(Bool(),           4), cfg.numPllus)
    // RX: Mesh → PLLU
    val rxValid = out Vec(Vec(Bool(),           4), cfg.numPllus)
    val rxData  = out Vec(Vec(Bits(144 bits),   4), cfg.numPllus)
    val rxReady = in  Vec(Vec(Bool(),           4), cfg.numPllus)
  }

  def idx(row: Int, col: Int): Int = row * cfg.meshCols + col

  val rows = cfg.meshRows
  val cols = cfg.meshCols

  // -------------------------------------------------------
  // 南北连线: 遍历每条垂直边 (row, row+1) × col
  //   upper = idx(row, col),  lower = idx(row+1, col)
  //   赋值: rxValid/rxData/txReady 各赋一次
  // -------------------------------------------------------
  for (row <- 0 until rows - 1) {
    for (col <- 0 until cols) {
      val upper = idx(row,     col)
      val lower = idx(row + 1, col)

      // upper → lower 方向: upper.south TX → lower.north RX
      io.rxValid(lower)(NORTH) := io.txValid(upper)(SOUTH)
      io.rxData(lower)(NORTH)  := io.txData(upper)(SOUTH)
      io.txReady(upper)(SOUTH) := io.rxReady(lower)(NORTH)

      // lower → upper 方向: lower.north TX → upper.south RX
      io.rxValid(upper)(SOUTH) := io.txValid(lower)(NORTH)
      io.rxData(upper)(SOUTH)  := io.txData(lower)(NORTH)
      io.txReady(lower)(NORTH) := io.rxReady(upper)(SOUTH)
    }
  }

  // -------------------------------------------------------
  // 东西连线: 遍历每条水平边 row × (col, col+1)
  //   left = idx(row, col),  right = idx(row, col+1)
  // -------------------------------------------------------
  for (row <- 0 until rows) {
    for (col <- 0 until cols - 1) {
      val left  = idx(row, col)
      val right = idx(row, col + 1)

      // left → right 方向: left.east TX → right.west RX
      io.rxValid(right)(WEST) := io.txValid(left)(EAST)
      io.rxData(right)(WEST)  := io.txData(left)(EAST)
      io.txReady(left)(EAST)  := io.rxReady(right)(WEST)

      // right → left 方向: right.west TX → left.east RX
      io.rxValid(left)(EAST)  := io.txValid(right)(WEST)
      io.rxData(left)(EAST)   := io.txData(right)(WEST)
      io.txReady(right)(WEST) := io.rxReady(left)(EAST)
    }
  }

  // -------------------------------------------------------
  // 边界默认值: 只对真正的边界端口赋值（每个信号恰好一次）
  // North边界 (row=0 的 North 方向)
  // South边界 (row=rows-1 的 South 方向)
  // East边界  (col=cols-1 的 East 方向)
  // West边界  (col=0 的 West 方向)
  // -------------------------------------------------------
  for (col <- 0 until cols) {
    val topId = idx(0, col)
    io.rxValid(topId)(NORTH) := False
    io.rxData(topId)(NORTH)  := B(0, 144 bits)
    io.txReady(topId)(NORTH) := True

    val botId = idx(rows - 1, col)
    io.rxValid(botId)(SOUTH) := False
    io.rxData(botId)(SOUTH)  := B(0, 144 bits)
    io.txReady(botId)(SOUTH) := True
  }

  for (row <- 0 until rows) {
    val leftId = idx(row, 0)
    io.rxValid(leftId)(WEST) := False
    io.rxData(leftId)(WEST)  := B(0, 144 bits)
    io.txReady(leftId)(WEST) := True

    val rightId = idx(row, cols - 1)
    io.rxValid(rightId)(EAST) := False
    io.rxData(rightId)(EAST)  := B(0, 144 bits)
    io.txReady(rightId)(EAST) := True
  }
}
