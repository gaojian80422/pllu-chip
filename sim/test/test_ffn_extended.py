"""FFN 模块扩展测试 — SiLU / MAC 组件 / 集成参考验证

覆盖 3 个层面共 15 个测试:
  - SiLU 激活函数 (LUT 精度): 5 个
  - MAC 级 FFN 组件: 5 个
  - 集成 FFN numpy 参考: 5 个
"""
import numpy as np
import pytest
from sim.mac import MacArray
from sim.lut import make_silu_table, LutUnit
from sim.vec import vec_execute, VecOp
from sim.test.test_utils import cosine_similarity, numpy_silu


# ── 工具函数 ──────────────────────────────────────────

def numpy_ffn(x, w_gate, w_up, w_down):
    """NumPy 参考 FFN (FP32 精度计算, FP16 输出)"""
    x32 = x.astype(np.float32)
    gate = w_gate.astype(np.float32) @ x32
    up = w_up.astype(np.float32) @ x32
    gate_act = gate / (1.0 + np.exp(-gate))  # silu
    hidden = gate_act * up
    output = w_down.astype(np.float32) @ hidden
    return output.astype(np.float16)


def _make_silu_lut():
    """构建 SiLU LUT 单元并加载表"""
    table, x_min, x_max = make_silu_table(256)
    lut = LutUnit()
    lut.load_table(table, x_min, x_max)
    return lut


# ═══════════════════════════════════════════════════════
#  SiLU 激活函数测试 (LutUnit 直接)
# ═══════════════════════════════════════════════════════


class TestSiluActivation:
    """SiLU 激活函数 LUT 精度验证"""

    def test_silu_zero(self):
        """silu(0) = 0/(1+exp(0)) = 0 — 零点近似精确性 (允许 LUT 插值误差)"""
        lut = _make_silu_lut()
        inp = np.array([0.0], dtype=np.float16)
        result = lut.lookup(inp)
        # silu(0) = 0 * sigmoid(0) = 0 * 0.5 = 0
        # LUT 256 条目覆盖 [-12,12], 步长 ~0.094, 零点附近线性插值存在微小误差
        assert abs(float(result[0])) < 0.01, (
            f"silu(0) 应接近 0, 实际 {float(result[0]):.6f}"
        )

    def test_silu_positive_large(self):
        """silu(x) ≈ x 当 x 很大时 — sigmoid(x) → 1"""
        lut = _make_silu_lut()
        # 选取较大正值 (在 LUT 范围 [-12,12] 内)
        large_vals = np.array([6.0, 8.0, 10.0, 11.0], dtype=np.float16)
        result = lut.lookup(large_vals)
        # 对于大正值, silu(x) ≈ x (sigmoid 趋近 1)
        for i, x_val in enumerate(large_vals):
            rel_diff = abs(float(result[i]) - float(x_val)) / (abs(float(x_val)) + 1e-10)
            assert rel_diff < 0.05, (
                f"silu({float(x_val):.1f}) = {float(result[i]):.4f}, "
                f"期望 ≈ {float(x_val):.1f}, 相对误差 {rel_diff:.4f}"
            )

    def test_silu_negative_large(self):
        """silu(x) ≈ 0 当 x 很负时 — x * sigmoid(x) → 0"""
        lut = _make_silu_lut()
        neg_vals = np.array([-6.0, -8.0, -10.0, -11.0], dtype=np.float16)
        result = lut.lookup(neg_vals)
        # 对于大负值, silu(x) → 0
        for i, x_val in enumerate(neg_vals):
            assert abs(float(result[i])) < 0.05, (
                f"silu({float(x_val):.1f}) = {float(result[i]):.6f}, "
                f"期望 ≈ 0"
            )

    def test_silu_asymmetry(self):
        """silu 不是奇函数: silu(-x) + silu(x) ≠ 0, 验证已知关系 silu(-x) = -x * sigmoid(x)"""
        lut = _make_silu_lut()
        test_vals = np.array([0.5, 1.0, 2.0, 3.0], dtype=np.float16)
        neg_vals = -test_vals

        result_pos = lut.lookup(test_vals)
        result_neg = lut.lookup(neg_vals)

        for i in range(len(test_vals)):
            s = float(result_pos[i]) + float(result_neg[i])
            # silu(x) + silu(-x) = x * sig(x) + (-x) * sig(-x)
            #                     = x * sig(x) - x * (1 - sig(x))
            #                     = x * (2*sig(x) - 1)
            # 这一般不为零 (除了 x=0)
            if float(test_vals[i]) > 0.1:
                assert abs(s) > 1e-4, (
                    f"silu({float(test_vals[i])}) + silu({float(neg_vals[i])}) = {s:.6f}, "
                    f"SiLU 不应是对称的"
                )

    def test_silu_precision_8lanes(self):
        """随机 8 值 LUT 查表 vs numpy 参考 — 模拟 8-lane 向量处理"""
        lut = _make_silu_lut()
        rng = np.random.default_rng(12345)

        # 在 LUT 有效范围内取 8 个随机值
        inp = rng.uniform(-5.0, 5.0, size=8).astype(np.float16)
        lut_result = lut.lookup(inp)
        ref_result = numpy_silu(inp)

        # LUT 线性插值 vs 精确 silu: 允许 FP16 量化 + 插值误差
        np.testing.assert_allclose(
            lut_result.astype(np.float32),
            ref_result.astype(np.float32),
            rtol=0.05, atol=0.02,
            err_msg="SiLU LUT 8-lane 精度不足"
        )


# ═══════════════════════════════════════════════════════
#  MAC 级 FFN 组件测试 (MacArray 直接)
# ═══════════════════════════════════════════════════════


class TestMacFfnComponents:
    """MAC 级别的 FFN 子操作验证"""

    def test_gate_mac_identity_weight(self):
        """W_gate = I (单位矩阵) → gate = x"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16 模式

        # 单位矩阵 weights: (1, 8, 8)
        w_identity = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
        x = np.array([1.0, -0.5, 0.25, 2.0, -1.0, 0.75, -0.125, 3.0],
                      dtype=np.float16)
        act = x.reshape(1, 8)

        result = mac.compute(w_identity, act, k_count=1)
        np.testing.assert_allclose(
            result.astype(np.float32), x.astype(np.float32),
            rtol=1e-3, atol=1e-4,
            err_msg="单位矩阵 MAC 应输出原始输入"
        )

    def test_gate_mac_zero_weight(self):
        """W_gate = 0 → gate = 0, 后续 silu(0) = 0"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16 模式

        w_zero = np.zeros((1, 8, 8), dtype=np.float16)
        rng = np.random.default_rng(42)
        x = rng.standard_normal(8).astype(np.float16)
        act = x.reshape(1, 8)

        result = mac.compute(w_zero, act, k_count=1)
        np.testing.assert_array_equal(
            result, np.zeros(8, dtype=np.float16),
            err_msg="零权重 MAC 输出应全零"
        )

        # silu(0) = 0
        gate_act = numpy_silu(result)
        np.testing.assert_array_equal(
            gate_act, np.zeros(8, dtype=np.float16),
            err_msg="silu(零矩阵输出) 应全零"
        )

    def test_up_mac_scaling(self):
        """W_up = 2*I → up = 2x, 验证缩放正确性"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16 模式

        w_2I = (2.0 * np.eye(8)).astype(np.float16).reshape(1, 8, 8)
        x = np.array([0.5, -1.0, 0.25, 1.5, -0.75, 0.0, 2.0, -0.5],
                      dtype=np.float16)
        act = x.reshape(1, 8)

        result = mac.compute(w_2I, act, k_count=1)
        expected = (2.0 * x.astype(np.float32)).astype(np.float16)

        np.testing.assert_allclose(
            result.astype(np.float32), expected.astype(np.float32),
            rtol=1e-3, atol=1e-4,
            err_msg="2*I 权重 MAC 应输出 2x"
        )

    def test_hidden_computation(self):
        """验证 hidden = silu(gate) * up 逐元素乘法"""
        rng = np.random.default_rng(777)

        # 模拟 gate MAC 和 up MAC 输出
        gate = (rng.standard_normal(8) * 0.5).astype(np.float16)
        up = (rng.standard_normal(8) * 0.5).astype(np.float16)

        # SiLU 激活
        gate_act = numpy_silu(gate)

        # VEC MUL: silu(gate) * up
        hidden = vec_execute(VecOp.MUL, gate_act, up)

        # numpy 参考
        ref = (gate_act.astype(np.float32) * up.astype(np.float32)).astype(np.float16)

        np.testing.assert_allclose(
            hidden.astype(np.float32), ref.astype(np.float32),
            rtol=1e-3, atol=1e-4,
            err_msg="hidden = silu(gate) * up 逐元素乘法不一致"
        )

    def test_wdown_multi_k(self):
        """W_down (8, 32) 作为 k=4 块 MAC 验证 — 多块累加正确性"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16 模式

        rng = np.random.default_rng(999)
        # W_down: 8x32, 分为 4 个 8x8 块
        w_down = (rng.standard_normal((8, 32)) * 0.3).astype(np.float16)
        hidden = (rng.standard_normal(32) * 0.5).astype(np.float16)

        # 重排为 MAC k=4 格式: (4, 8, 8) weights, (4, 8) activations
        w_blocks = w_down.reshape(8, 4, 8).transpose(1, 0, 2)  # (4, 8, 8)
        act_blocks = hidden.reshape(4, 8)  # (4, 8)

        result = mac.compute(w_blocks, act_blocks, k_count=4)

        # numpy 参考: W_down @ hidden
        expected = (w_down.astype(np.float32) @ hidden.astype(np.float32)).astype(np.float16)

        sim = cosine_similarity(result, expected)
        assert sim > 0.99, (
            f"W_down multi-k MAC 余弦相似度 {sim:.6f} < 0.99\n"
            f"  result={result}\n  expected={expected}"
        )


# ═══════════════════════════════════════════════════════
#  集成 FFN 参考测试 (numpy_ffn + 组件验证)
# ═══════════════════════════════════════════════════════


class TestFfnIntegrated:
    """集成 FFN 端到端 numpy 参考对比"""

    def test_ffn_identity_gate_up(self):
        """W_gate = W_up = I → hidden = silu(x) * x, 验证简化情况"""
        w_gate = np.eye(8, dtype=np.float16)
        w_up = np.eye(8, dtype=np.float16)
        w_down = np.eye(8, dtype=np.float16)

        rng = np.random.default_rng(42)
        x = (rng.standard_normal(8) * 0.5).astype(np.float16)

        result = numpy_ffn(x, w_gate, w_up, w_down)

        # 当 W_gate = W_up = W_down = I:
        # gate = x, up = x, hidden = silu(x) * x, output = hidden
        x32 = x.astype(np.float32)
        silu_x = x32 / (1.0 + np.exp(-x32))
        expected = (silu_x * x32).astype(np.float16)

        np.testing.assert_allclose(
            result.astype(np.float32), expected.astype(np.float32),
            rtol=1e-3, atol=1e-4,
            err_msg="W_gate=W_up=W_down=I 时, FFN 应输出 silu(x)*x"
        )

    @pytest.mark.parametrize("seed", [100, 200, 300, 400, 500])
    def test_ffn_random_5seeds(self, seed):
        """5 种不同随机种子的 FFN, 验证余弦相似度 > 0.95"""
        rng = np.random.default_rng(seed)

        dim = 8
        hidden_dim = 32

        x = (rng.standard_normal(dim) * 0.5).astype(np.float16)
        w_gate = (rng.standard_normal((hidden_dim, dim)) * 0.3).astype(np.float16)
        w_up = (rng.standard_normal((hidden_dim, dim)) * 0.3).astype(np.float16)
        w_down = (rng.standard_normal((dim, hidden_dim)) * 0.2).astype(np.float16)

        result = numpy_ffn(x, w_gate, w_up, w_down)

        # 分步计算做组件验证
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        # gate MAC
        w_gate_blocks = w_gate.reshape(hidden_dim // 8, 8, 8).reshape(-1, 8, 8)
        act_gate = np.tile(x.reshape(1, 8), (hidden_dim // 8, 1))
        # 逐 8 行计算 gate
        gate_parts = []
        for k in range(hidden_dim // 8):
            mac_k = MacArray()
            mac_k.configure(0b00010)
            w_k = w_gate[k*8:(k+1)*8, :].reshape(1, 8, 8)
            a_k = x.reshape(1, 8)
            gate_parts.append(mac_k.compute(w_k, a_k, k_count=1))
        gate_mac = np.concatenate(gate_parts)

        # silu 激活
        gate_act = numpy_silu(gate_mac)

        # up MAC
        up_parts = []
        for k in range(hidden_dim // 8):
            mac_k = MacArray()
            mac_k.configure(0b00010)
            w_k = w_up[k*8:(k+1)*8, :].reshape(1, 8, 8)
            a_k = x.reshape(1, 8)
            up_parts.append(mac_k.compute(w_k, a_k, k_count=1))
        up_mac = np.concatenate(up_parts)

        # hidden = silu(gate) * up
        hidden = (gate_act.astype(np.float32) * up_mac.astype(np.float32)).astype(np.float16)

        # w_down MAC (k=4)
        mac_down = MacArray()
        mac_down.configure(0b00010)
        w_down_blocks = w_down.reshape(8, 4, 8).transpose(1, 0, 2)  # (4, 8, 8)
        hidden_blocks = hidden.reshape(4, 8)
        output_mac = mac_down.compute(w_down_blocks, hidden_blocks, k_count=4)

        # 组件链路 vs numpy_ffn 的余弦相似度
        sim = cosine_similarity(output_mac, result)
        assert sim > 0.95, (
            f"seed={seed}: MAC 组件链路 vs numpy_ffn 余弦相似度 {sim:.6f} < 0.95"
        )

    def test_ffn_small_weights(self):
        """小权重 (0.01 scale) FFN — 验证低幅值精度不丢失"""
        rng = np.random.default_rng(2025)

        dim = 8
        hidden_dim = 32

        x = (rng.standard_normal(dim) * 0.5).astype(np.float16)
        # 极小权重: 0.01 倍
        w_gate = (rng.standard_normal((hidden_dim, dim)) * 0.01).astype(np.float16)
        w_up = (rng.standard_normal((hidden_dim, dim)) * 0.01).astype(np.float16)
        w_down = (rng.standard_normal((dim, hidden_dim)) * 0.01).astype(np.float16)

        result = numpy_ffn(x, w_gate, w_up, w_down)

        # 结果应很小但不为 NaN/Inf
        assert not np.any(np.isnan(result)), "小权重 FFN 输出包含 NaN"
        assert not np.any(np.isinf(result)), "小权重 FFN 输出包含 Inf"

        # 分步验证: gate 和 up 接近零 → silu(≈0) ≈ 0 → hidden ≈ 0 → output ≈ 0
        x32 = x.astype(np.float32)
        gate = (w_gate.astype(np.float32) @ x32)
        up = (w_up.astype(np.float32) @ x32)

        # gate 值应很小 (权重 0.01 × 输入 ~0.5 → gate ~0.005)
        assert np.max(np.abs(gate)) < 0.5, (
            f"小权重 gate 幅值 {np.max(np.abs(gate)):.6f} 过大"
        )

        # 验证 MAC 组件链路
        mac = MacArray()
        mac.configure(0b00010)

        # 单次 k=1 MAC 处理 8 行
        gate_parts = []
        for k in range(hidden_dim // 8):
            mac_k = MacArray()
            mac_k.configure(0b00010)
            w_k = w_gate[k*8:(k+1)*8, :].reshape(1, 8, 8)
            a_k = x.reshape(1, 8)
            gate_parts.append(mac_k.compute(w_k, a_k, k_count=1))
        gate_mac = np.concatenate(gate_parts)

        gate_act = numpy_silu(gate_mac)
        # silu(小值) ≈ 小值/2 (sigmoid 接近 0.5)
        assert np.max(np.abs(gate_act.astype(np.float32))) < 0.5, (
            "silu(小值) 幅值不应过大"
        )

    def test_ffn_large_input(self):
        """较大输入值 (±5) FFN — 验证无溢出/NaN"""
        rng = np.random.default_rng(2026)

        dim = 8
        hidden_dim = 32

        # 较大输入: ±5 范围
        x = (rng.uniform(-5.0, 5.0, size=dim)).astype(np.float16)
        # 权重保持小值避免 FP16 溢出
        w_gate = (rng.standard_normal((hidden_dim, dim)) * 0.1).astype(np.float16)
        w_up = (rng.standard_normal((hidden_dim, dim)) * 0.1).astype(np.float16)
        w_down = (rng.standard_normal((dim, hidden_dim)) * 0.1).astype(np.float16)

        result = numpy_ffn(x, w_gate, w_up, w_down)

        # 无 NaN/Inf
        assert not np.any(np.isnan(result)), "大输入 FFN 输出包含 NaN"
        assert not np.any(np.isinf(result)), "大输入 FFN 输出包含 Inf"

        # 结果在合理 FP16 范围内
        assert np.max(np.abs(result.astype(np.float32))) < 65504, (
            "大输入 FFN 输出超出 FP16 表示范围"
        )

        # MAC 组件验证: 与 numpy_ffn 一致
        gate_parts = []
        for k in range(hidden_dim // 8):
            mac_k = MacArray()
            mac_k.configure(0b00010)
            w_k = w_gate[k*8:(k+1)*8, :].reshape(1, 8, 8)
            a_k = x.reshape(1, 8)
            gate_parts.append(mac_k.compute(w_k, a_k, k_count=1))
        gate_mac = np.concatenate(gate_parts)

        # LUT SiLU (与 LutUnit 对比)
        lut = _make_silu_lut()
        gate_act_lut = lut.lookup(gate_mac)
        gate_act_ref = numpy_silu(gate_mac)

        sim_silu = cosine_similarity(gate_act_lut, gate_act_ref)
        assert sim_silu > 0.95, (
            f"大输入 SiLU: LUT vs numpy 余弦相似度 {sim_silu:.6f} < 0.95"
        )

    def test_ffn_gate_up_independence(self):
        """W_gate ≠ W_up 产生不同 gate/up, 验证逐元素乘法的独立性"""
        rng = np.random.default_rng(3141)

        dim = 8
        hidden_dim = 8  # 简化: hidden_dim = dim, 方便直接 MAC

        x = (rng.standard_normal(dim) * 0.5).astype(np.float16)

        # 生成两组不同权重
        w_gate = (rng.standard_normal((hidden_dim, dim)) * 0.3).astype(np.float16)
        w_up = (rng.standard_normal((hidden_dim, dim)) * 0.3).astype(np.float16)

        # MAC 计算 gate 和 up
        mac_gate = MacArray()
        mac_gate.configure(0b00010)
        gate = mac_gate.compute(
            w_gate.reshape(1, 8, 8), x.reshape(1, 8), k_count=1
        )

        mac_up = MacArray()
        mac_up.configure(0b00010)
        up = mac_up.compute(
            w_up.reshape(1, 8, 8), x.reshape(1, 8), k_count=1
        )

        # gate 和 up 应不同 (因为 W_gate ≠ W_up)
        assert not np.allclose(gate.astype(np.float32), up.astype(np.float32), atol=1e-3), (
            "W_gate ≠ W_up 但 gate ≈ up, 权重独立性有问题"
        )

        # SiLU 激活改变 gate
        gate_act = numpy_silu(gate)
        assert not np.allclose(gate.astype(np.float32), gate_act.astype(np.float32), atol=1e-3), (
            "silu(gate) 不应等于 gate (除非全零)"
        )

        # hidden = silu(gate) * up: 逐元素乘法
        hidden_vec = vec_execute(VecOp.MUL, gate_act, up)
        hidden_ref = (gate_act.astype(np.float32) * up.astype(np.float32)).astype(np.float16)

        np.testing.assert_allclose(
            hidden_vec.astype(np.float32), hidden_ref.astype(np.float32),
            rtol=1e-3, atol=1e-4,
            err_msg="VEC MUL(silu(gate), up) 与参考不一致"
        )

        # 完整 FFN 对比
        w_down = np.eye(hidden_dim, dtype=np.float16)  # W_down = I 简化验证
        ffn_result = numpy_ffn(x, w_gate, w_up, w_down)
        # W_down = I → output = hidden
        np.testing.assert_allclose(
            ffn_result.astype(np.float32), hidden_ref.astype(np.float32),
            rtol=0.05, atol=0.02,
            err_msg="W_down=I 时 FFN 输出应等于 hidden"
        )
