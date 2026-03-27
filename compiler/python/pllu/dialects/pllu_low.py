"""
PlluLow Dialect Python wrapper — 42 个低级 op

每个 op 类提供：
  - OPERATION_NAME: 操作符完整名称字符串
  - build(**kwargs): 静态方法，使用 Operation.create() 构造 op
  - isa(op): 静态方法，检查 op 是否属于该类型
  - 属性 getter 静态方法（如 dst/src1/imm 等）
"""

from mlir.ir import (
    Context,
    Operation,
    IntegerAttr,
    IntegerType,
    Location,
    InsertionPoint,
)


# ============================================================
# 公共辅助函数
# ============================================================

def _i32():
    """返回 i32 整数类型"""
    return IntegerType.get_signless(32)


def _i32_attr(val):
    """构造 i32 整数属性"""
    return IntegerAttr.get(_i32(), int(val))


def _get_i32(op, name, default=0):
    """从 op 属性中读取 i32 整数值，失败时返回 default"""
    try:
        return IntegerAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


# ============================================================
# 数据移动类（8个）
# ============================================================

class NopOp:
    """空操作，无属性"""
    OPERATION_NAME = "pllu_low.nop"

    @staticmethod
    def build():
        """构造 nop op"""
        return Operation.create(NopOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        """检查 op 是否为 NopOp"""
        return str(op.name) == NopOp.OPERATION_NAME


class LoadImmOp:
    """立即数加载：R[dst] = imm"""
    OPERATION_NAME = "pllu_low.load_imm"

    @staticmethod
    def build(dst, imm):
        """构造 load_imm op"""
        return Operation.create(
            LoadImmOp.OPERATION_NAME,
            attributes={"dst": _i32_attr(dst), "imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == LoadImmOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class LoadL1Op:
    """L1 SRAM 标量加载：R[dst] = L1[R[src1] + imm]"""
    OPERATION_NAME = "pllu_low.load_l1"

    @staticmethod
    def build(dst, src1, imm):
        return Operation.create(
            LoadL1Op.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == LoadL1Op.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class StoreL1Op:
    """L1 SRAM 标量存储：L1[R[src1] + imm] = R[src2]"""
    OPERATION_NAME = "pllu_low.store_l1"

    @staticmethod
    def build(src2, src1, imm):
        return Operation.create(
            StoreL1Op.OPERATION_NAME,
            attributes={
                "src2": _i32_attr(src2),
                "src1": _i32_attr(src1),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == StoreL1Op.OPERATION_NAME

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class LoadL1VOp:
    """L1 SRAM 向量加载：VRF ← L1[R[src1]]"""
    OPERATION_NAME = "pllu_low.load_l1_v"

    @staticmethod
    def build(dst, src1):
        return Operation.create(
            LoadL1VOp.OPERATION_NAME,
            attributes={"dst": _i32_attr(dst), "src1": _i32_attr(src1)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == LoadL1VOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")


class MoveOp:
    """寄存器移动：R[dst] = R[src1]"""
    OPERATION_NAME = "pllu_low.move"

    @staticmethod
    def build(dst, src1):
        return Operation.create(
            MoveOp.OPERATION_NAME,
            attributes={"dst": _i32_attr(dst), "src1": _i32_attr(src1)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == MoveOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")


class L2LoadVOp:
    """L2 SRAM 向量加载：VRF ← L2[R[src1] + imm]"""
    OPERATION_NAME = "pllu_low.l2_load_v"

    @staticmethod
    def build(dst, src1, imm):
        return Operation.create(
            L2LoadVOp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == L2LoadVOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class L2StoreVOp:
    """L2 SRAM 向量存储：L2[R[src1] + imm] ← VRF[src2]"""
    OPERATION_NAME = "pllu_low.l2_store_v"

    @staticmethod
    def build(src2, src1, imm):
        return Operation.create(
            L2StoreVOp.OPERATION_NAME,
            attributes={
                "src2": _i32_attr(src2),
                "src1": _i32_attr(src1),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == L2StoreVOp.OPERATION_NAME

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


# ============================================================
# 计算触发类（8个）
# ============================================================

class MacStartOp:
    """启动 MAC 阵列计算"""
    OPERATION_NAME = "pllu_low.mac_start"

    @staticmethod
    def build(src1, src2, imm):
        return Operation.create(
            MacStartOp.OPERATION_NAME,
            attributes={
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == MacStartOp.OPERATION_NAME

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class MacConfigOp:
    """配置 MAC 精度模式（imm: 0=W4A4, 1=W4A8, 2=FP16）"""
    OPERATION_NAME = "pllu_low.mac_config"

    @staticmethod
    def build(imm):
        return Operation.create(
            MacConfigOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == MacConfigOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class VecOpOp:
    """向量 ALU 操作（4个属性：dst, src1, src2, imm）"""
    OPERATION_NAME = "pllu_low.vec_op"

    @staticmethod
    def build(dst, src1, src2, imm):
        return Operation.create(
            VecOpOp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == VecOpOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class LutExecOp:
    """LUT 查表操作"""
    OPERATION_NAME = "pllu_low.lut_exec"

    @staticmethod
    def build(dst, src1, imm):
        return Operation.create(
            LutExecOp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == LutExecOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class ReduceOpOp:
    """归约操作（sum/max/argmax/prefix_scan）"""
    OPERATION_NAME = "pllu_low.reduce_op"

    @staticmethod
    def build(dst, src1, imm):
        return Operation.create(
            ReduceOpOp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == ReduceOpOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class PqPushOp:
    """Priority Queue 入队"""
    OPERATION_NAME = "pllu_low.pq_push"

    @staticmethod
    def build(src1):
        return Operation.create(
            PqPushOp.OPERATION_NAME,
            attributes={"src1": _i32_attr(src1)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == PqPushOp.OPERATION_NAME

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")


class PqPopOp:
    """Priority Queue 出队"""
    OPERATION_NAME = "pllu_low.pq_pop"

    @staticmethod
    def build(dst):
        return Operation.create(
            PqPopOp.OPERATION_NAME,
            attributes={"dst": _i32_attr(dst)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == PqPopOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")


class PqResetOp:
    """Priority Queue 重置"""
    OPERATION_NAME = "pllu_low.pq_reset"

    @staticmethod
    def build(imm):
        return Operation.create(
            PqResetOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == PqResetOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


# ============================================================
# 配置类（5个）
# ============================================================

class SetRouteOp:
    """设置反馈 Mux 路由"""
    OPERATION_NAME = "pllu_low.set_route"

    @staticmethod
    def build(src1):
        return Operation.create(
            SetRouteOp.OPERATION_NAME,
            attributes={"src1": _i32_attr(src1)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == SetRouteOp.OPERATION_NAME

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")


class SetLutOp:
    """加载 LUT 表（同时设置 range_min/range_max/table）"""
    OPERATION_NAME = "pllu_low.set_lut"

    @staticmethod
    def build(src1, imm):
        return Operation.create(
            SetLutOp.OPERATION_NAME,
            attributes={"src1": _i32_attr(src1), "imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == SetLutOp.OPERATION_NAME

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class SetPrecOp:
    """设置计算精度模式"""
    OPERATION_NAME = "pllu_low.set_prec"

    @staticmethod
    def build(imm):
        return Operation.create(
            SetPrecOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == SetPrecOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class ConfigMsgOp:
    """配置消息接口"""
    OPERATION_NAME = "pllu_low.config_msg"

    @staticmethod
    def build(src1, imm):
        return Operation.create(
            ConfigMsgOp.OPERATION_NAME,
            attributes={"src1": _i32_attr(src1), "imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == ConfigMsgOp.OPERATION_NAME

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class MacSetScaleOp:
    """设置 MAC dequant 缩放因子"""
    OPERATION_NAME = "pllu_low.mac_set_scale"

    @staticmethod
    def build(src1):
        return Operation.create(
            MacSetScaleOp.OPERATION_NAME,
            attributes={"src1": _i32_attr(src1)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == MacSetScaleOp.OPERATION_NAME

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")


# ============================================================
# DMA 类（4个）
# ============================================================

class DmaReqOp:
    """DMA 1D 请求"""
    OPERATION_NAME = "pllu_low.dma_req"

    @staticmethod
    def build(src1, src2, imm):
        return Operation.create(
            DmaReqOp.OPERATION_NAME,
            attributes={
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaReqOp.OPERATION_NAME

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class DmaReq2dOp:
    """DMA 2D 请求（带 dst 目标寄存器）"""
    OPERATION_NAME = "pllu_low.dma_req_2d"

    @staticmethod
    def build(dst, src1, src2, imm):
        return Operation.create(
            DmaReq2dOp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaReq2dOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class SwapBufferOp:
    """交换双缓冲区（active_buf XOR 1），无属性"""
    OPERATION_NAME = "pllu_low.swap_buffer"

    @staticmethod
    def build():
        return Operation.create(SwapBufferOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        return str(op.name) == SwapBufferOp.OPERATION_NAME


class DmaWaitOp:
    """等待 DMA 完成，无属性"""
    OPERATION_NAME = "pllu_low.dma_wait"

    @staticmethod
    def build():
        return Operation.create(DmaWaitOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        return str(op.name) == DmaWaitOp.OPERATION_NAME


# ============================================================
# 同步类（4个）
# ============================================================

class WaitDoneOp:
    """等待计算单元完成（imm 标识哪个单元）"""
    OPERATION_NAME = "pllu_low.wait_done"

    @staticmethod
    def build(imm):
        return Operation.create(
            WaitDoneOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == WaitDoneOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class WaitMsgOp:
    """等待消息接口消息（imm 为通道 ID）"""
    OPERATION_NAME = "pllu_low.wait_msg"

    @staticmethod
    def build(imm):
        return Operation.create(
            WaitMsgOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == WaitMsgOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class BarrierOp:
    """Barrier 同步（imm 为掩码）"""
    OPERATION_NAME = "pllu_low.barrier"

    @staticmethod
    def build(imm):
        return Operation.create(
            BarrierOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == BarrierOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class SendMsgOp:
    """发送消息"""
    OPERATION_NAME = "pllu_low.send_msg"

    @staticmethod
    def build(src1, src2, imm):
        return Operation.create(
            SendMsgOp.OPERATION_NAME,
            attributes={
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == SendMsgOp.OPERATION_NAME

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


# ============================================================
# 控制流类（5个）
# ============================================================

class LoopStartOp:
    """循环开始（imm 为循环次数）"""
    OPERATION_NAME = "pllu_low.loop_start"

    @staticmethod
    def build(imm):
        return Operation.create(
            LoopStartOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == LoopStartOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class LoopEndOp:
    """循环结束标记，无属性"""
    OPERATION_NAME = "pllu_low.loop_end"

    @staticmethod
    def build():
        return Operation.create(LoopEndOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        return str(op.name) == LoopEndOp.OPERATION_NAME


class BranchIfOp:
    """条件跳转：if R[src1] != 0 then PC += imm"""
    OPERATION_NAME = "pllu_low.branch_if"

    @staticmethod
    def build(src1, imm):
        return Operation.create(
            BranchIfOp.OPERATION_NAME,
            attributes={"src1": _i32_attr(src1), "imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == BranchIfOp.OPERATION_NAME

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class BranchOp:
    """无条件跳转：PC += imm"""
    OPERATION_NAME = "pllu_low.branch"

    @staticmethod
    def build(imm):
        return Operation.create(
            BranchOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(imm)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == BranchOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class HaltOp:
    """停止执行，无属性"""
    OPERATION_NAME = "pllu_low.halt"

    @staticmethod
    def build():
        return Operation.create(HaltOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        return str(op.name) == HaltOp.OPERATION_NAME


# ============================================================
# 寄存器算术类（8个）
# ============================================================

class AddROp:
    """整数加法：R[dst] = R[src1] + R[src2]"""
    OPERATION_NAME = "pllu_low.add_r"

    @staticmethod
    def build(dst, src1, src2):
        return Operation.create(
            AddROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == AddROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")


class SubROp:
    """整数减法：R[dst] = R[src1] - R[src2]"""
    OPERATION_NAME = "pllu_low.sub_r"

    @staticmethod
    def build(dst, src1, src2):
        return Operation.create(
            SubROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == SubROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")


class MulROp:
    """整数乘法：R[dst] = R[src1] × R[src2]"""
    OPERATION_NAME = "pllu_low.mul_r"

    @staticmethod
    def build(dst, src1, src2):
        return Operation.create(
            MulROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == MulROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")


class ShlROp:
    """左移：R[dst] = R[src1] << imm"""
    OPERATION_NAME = "pllu_low.shl_r"

    @staticmethod
    def build(dst, src1, imm):
        return Operation.create(
            ShlROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == ShlROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class ShrROp:
    """右移：R[dst] = R[src1] >> imm"""
    OPERATION_NAME = "pllu_low.shr_r"

    @staticmethod
    def build(dst, src1, imm):
        return Operation.create(
            ShrROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == ShrROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class AndROp:
    """按位与：R[dst] = R[src1] & R[src2]"""
    OPERATION_NAME = "pllu_low.and_r"

    @staticmethod
    def build(dst, src1, src2):
        return Operation.create(
            AndROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == AndROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")


class OrROp:
    """按位或：R[dst] = R[src1] | R[src2]"""
    OPERATION_NAME = "pllu_low.or_r"

    @staticmethod
    def build(dst, src1, src2):
        return Operation.create(
            OrROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == OrROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")


class CmpROp:
    """比较操作：R[dst] = compare(R[src1], R[src2], mode=imm)"""
    OPERATION_NAME = "pllu_low.cmp_r"

    @staticmethod
    def build(dst, src1, src2, imm):
        return Operation.create(
            CmpROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
                "imm": _i32_attr(imm),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == CmpROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


# ============================================================
# 子程序调用（2个）
# ============================================================

class CallOp:
    """CALL imm — 压入 PC+1 到 RAS，跳转到 imm 地址"""
    OPERATION_NAME = "pllu_low.call"

    @staticmethod
    def build(target_addr):
        return Operation.create(
            CallOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(target_addr)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == CallOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class RetOp:
    """RET — 弹出 RAS 栈顶恢复 PC"""
    OPERATION_NAME = "pllu_low.ret"

    @staticmethod
    def build():
        return Operation.create(RetOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        return str(op.name) == RetOp.OPERATION_NAME


# ============================================================
# 间接寻址 + 16-bit 立即数 + Overlay（4个）
# ============================================================

class LoadL1ROp:
    """寄存器间接读 L1: R[dst] = L1[(R[src1]+R[src2])*2]"""
    OPERATION_NAME = "pllu_low.load_l1_r"

    @staticmethod
    def build(dst, src1, src2):
        return Operation.create(
            LoadL1ROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == LoadL1ROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")


class StoreL1ROp:
    """寄存器间接写 L1: L1[(R[src1]+R[src2])*2] = R[dst]"""
    OPERATION_NAME = "pllu_low.store_l1_r"

    @staticmethod
    def build(dst, src1, src2):
        return Operation.create(
            StoreL1ROp.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "src1": _i32_attr(src1),
                "src2": _i32_attr(src2),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == StoreL1ROp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def src1(op) -> int:
        return _get_i32(op, "src1")

    @staticmethod
    def src2(op) -> int:
        return _get_i32(op, "src2")


class LoadImm16Op:
    """16-bit 立即数加载: R[dst] = imm16"""
    OPERATION_NAME = "pllu_low.load_imm16"

    @staticmethod
    def build(dst, imm16):
        return Operation.create(
            LoadImm16Op.OPERATION_NAME,
            attributes={
                "dst": _i32_attr(dst),
                "imm16": _i32_attr(imm16),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == LoadImm16Op.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")

    @staticmethod
    def imm16(op) -> int:
        return _get_i32(op, "imm16")


class OverlayLoadOp:
    """Overlay 代码段加载: L2→IRAM, PC=0"""
    OPERATION_NAME = "pllu_low.overlay_load"

    @staticmethod
    def build(overlay_id):
        return Operation.create(
            OverlayLoadOp.OPERATION_NAME,
            attributes={"imm": _i32_attr(overlay_id)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == OverlayLoadOp.OPERATION_NAME

    @staticmethod
    def imm(op) -> int:
        return _get_i32(op, "imm")


class PushOp:
    """PUSH dst — L1[SP*2] = R[dst]; SP++"""
    OPERATION_NAME = "pllu_low.push"

    @staticmethod
    def build(dst):
        return Operation.create(
            PushOp.OPERATION_NAME,
            attributes={"dst": _i32_attr(dst)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == PushOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")


class PopOp:
    """POP dst — SP--; R[dst] = L1[SP*2]"""
    OPERATION_NAME = "pllu_low.pop"

    @staticmethod
    def build(dst):
        return Operation.create(
            PopOp.OPERATION_NAME,
            attributes={"dst": _i32_attr(dst)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == PopOp.OPERATION_NAME

    @staticmethod
    def dst(op) -> int:
        return _get_i32(op, "dst")


# ============================================================
# 全局映射表
# ============================================================

ALL_OPS = {cls.OPERATION_NAME: cls for cls in [
    # 数据移动
    NopOp,
    LoadImmOp,
    LoadL1Op,
    StoreL1Op,
    LoadL1VOp,
    MoveOp,
    L2LoadVOp,
    L2StoreVOp,
    # 计算触发
    MacStartOp,
    MacConfigOp,
    VecOpOp,
    LutExecOp,
    ReduceOpOp,
    PqPushOp,
    PqPopOp,
    PqResetOp,
    # 配置
    SetRouteOp,
    SetLutOp,
    SetPrecOp,
    ConfigMsgOp,
    MacSetScaleOp,
    # DMA
    DmaReqOp,
    DmaReq2dOp,
    SwapBufferOp,
    DmaWaitOp,
    # 同步
    WaitDoneOp,
    WaitMsgOp,
    BarrierOp,
    SendMsgOp,
    # 控制流
    LoopStartOp,
    LoopEndOp,
    BranchIfOp,
    BranchOp,
    HaltOp,
    CallOp,
    RetOp,
    # 间接寻址 + 16-bit 立即数 + Overlay
    LoadL1ROp,
    StoreL1ROp,
    LoadImm16Op,
    OverlayLoadOp,
    PushOp,
    PopOp,
    # 寄存器算术
    AddROp,
    SubROp,
    MulROp,
    ShlROp,
    ShrROp,
    AndROp,
    OrROp,
    CmpROp,
]}
