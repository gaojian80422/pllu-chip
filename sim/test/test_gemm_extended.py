"""GEMM 扩展测试: MacArray 单元测试 + Tile 集成测试

覆盖范围:
  - MacArray FP16 模式: 单位矩阵/零矩阵/对角矩阵/负权重/全1/稀疏行/大值/小值/多K累加/精度对比
  - Tile 微程序 GEMM: 单位权重/统一权重/确定性/大激活/小激活
"""
import numpy as np
import pytest
from sim.mac import MacArray
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.test.test_utils import cosine_similarity

pytestmark = pytest.mark.smoke


# ---------------------------------------------------------------------------
# 辅助: 构建 Tile GEMM 微程序 (与 test_gemm.py 完全相同的指令序列)
# ---------------------------------------------------------------------------
def _build_gemm_program():
    """构建 64 PLLU 独立 8×8 FP16 GEMM 微程序

    每 PLLU 从 DRAM[pllu_id*256] 读权重(128B), DRAM[pllu_id*256+128] 读输入(16B),
    MAC 计算后将结果(16B) 写回 DRAM[pllu_id*256+128]。
    """
    return [
        # 计算 DRAM 偏移: R3 = R1 × 16
        encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=16)),
        encode(Instruction(Opcode.MUL_R, dst=3, src1=1, src2=4)),
        # DMA DRAM→L1(DMA半区): 权重 128B
        encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),   # R5=0 (L1 slot 0)
        encode(Instruction(Opcode.DMA_REQ, src1=3, src2=5, imm=8)),  # 8×16=128B
        # DMA DRAM→L1(DMA半区): 输入 16B
        encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=8)),
        encode(Instruction(Opcode.ADD_R, dst=6, src1=3, src2=6)),    # R6=R3+8
        encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=16)),  # R7=16 (L1 slot 0x100)
        encode(Instruction(Opcode.DMA_REQ, src1=6, src2=7, imm=1)),  # 1×16=16B
        # SWAP_BUFFER: DMA半区 → 计算半区
        encode(Instruction(Opcode.SWAP_BUFFER)),
        # MAC FP16: weight@L1[0], input@L1[0x100], k=1
        encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
        encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=0)),   # R8=0
        encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=16)),  # R9=16
        encode(Instruction(Opcode.MAC_START, src1=8, src2=9, imm=1)),
        # SWAP_BUFFER: 计算半区(含MAC结果)→ DMA半区
        encode(Instruction(Opcode.SWAP_BUFFER)),
        # DMA L1→DRAM: 结果 16B 写回
        encode(Instruction(Opcode.DMA_REQ, src1=7, src2=6,
                           imm=1 | (0 << 10) | (1 << 12))),
        encode(Instruction(Opcode.HALT)),
    ]


def _run_tile_gemm(weights_list, activations_list):
    """运行 Tile GEMM 并返回每个 PLLU 的结果和预期值

    Args:
        weights_list: 长度 64 的列表, 每个元素为 (8,8) FP16 权重矩阵
        activations_list: 长度 64 的列表, 每个元素为 (8,) FP16 激活向量

    Returns:
        (results, expected): 各为长度 64 的列表, 每个元素为 (8,) FP16 数组
    """
    tile = Tile(rows=8, cols=8, dram_size=1024 * 1024)

    all_expected = []
    for i in range(64):
        w = weights_list[i].astype(np.float16)
        x = activations_list[i].astype(np.float16)
        offset = i * 256
        tile.dram_write_block(offset, w.tobytes())
        tile.dram_write_block(offset + 128, x.tobytes())
        expected = (w.astype(np.float32) @ x.astype(np.float32)).astype(np.float16)
        all_expected.append(expected)

    prog = _build_gemm_program()
    tile.load_program(prog)
    tile.write_pllu_ids()
    tile.set_dma_bases(weight=0)
    tile.run(max_cycles=100_000)

    results = []
    for i in range(64):
        result_bytes = tile.dram_read_block(i * 256 + 128, 16)
        result = np.frombuffer(result_bytes, dtype=np.float16)
        results.append(result)

    return results, all_expected


# ===========================================================================
# MacArray 单元测试
# ===========================================================================

class TestMacArrayExtended:
    """MacArray FP16 模式扩展测试"""

    def test_mac_identity_weight(self):
        """单位矩阵权重: 输出应等于输入"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16 模式

        weights = np.eye(8, dtype=np.float16).reshape(1, 8, 8)
        activations = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],
                               dtype=np.float16).reshape(1, 8)

        result = mac.compute(weights, activations, k_count=1)
        np.testing.assert_allclose(
            result.astype(np.float32),
            activations.reshape(8).astype(np.float32),
            rtol=1e-3,
            err_msg="单位矩阵权重: 输出应等于输入"
        )

    def test_mac_zero_weight(self):
        """全零权重: 输出应全为零"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        weights = np.zeros((1, 8, 8), dtype=np.float16)
        activations = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],
                               dtype=np.float16).reshape(1, 8)

        result = mac.compute(weights, activations, k_count=1)
        np.testing.assert_allclose(
            result.astype(np.float32),
            np.zeros(8, dtype=np.float32),
            atol=1e-6,
            err_msg="全零权重: 输出应全为零"
        )

    def test_mac_diagonal_weight(self):
        """对角矩阵权重: 输出应为输入的逐元素缩放"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        scale_values = np.array([0.5, 1.0, 1.5, 2.0, 2.5, 3.0, 3.5, 4.0],
                                dtype=np.float16)
        weights = np.diag(scale_values).reshape(1, 8, 8)
        activations = np.array([2.0, 4.0, 6.0, 8.0, 10.0, 12.0, 14.0, 16.0],
                               dtype=np.float16).reshape(1, 8)

        result = mac.compute(weights, activations, k_count=1)
        expected = (scale_values.astype(np.float32) *
                    activations.reshape(8).astype(np.float32)).astype(np.float16)
        np.testing.assert_allclose(
            result.astype(np.float32),
            expected.astype(np.float32),
            rtol=1e-3,
            err_msg="对角矩阵权重: 输出应为逐元素缩放"
        )

    def test_mac_negative_weights(self):
        """全负权重: 验证负数乘法正确"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        rng = np.random.default_rng(42)
        weights = -np.abs(rng.standard_normal((1, 8, 8)).astype(np.float16))
        activations = np.abs(rng.standard_normal((1, 8)).astype(np.float16))

        result = mac.compute(weights, activations, k_count=1)
        # 全负权重×正激活 → 每个输出应 <= 0
        assert np.all(result <= 0), (
            f"全负权重乘正激活, 输出应全非正, 实际: {result}"
        )

        # 验证数值精度
        expected = (weights.reshape(8, 8).astype(np.float32) @
                    activations.reshape(8).astype(np.float32)).astype(np.float16)
        sim = cosine_similarity(result, expected)
        assert sim > 0.999, f"全负权重精度不足, cosine_sim={sim:.6f}"

    def test_mac_ones_weight(self):
        """全1权重: 每个输出应等于输入之和"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        weights = np.ones((1, 8, 8), dtype=np.float16)
        activations = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],
                               dtype=np.float16).reshape(1, 8)

        result = mac.compute(weights, activations, k_count=1)
        expected_sum = np.float16(np.sum(activations))
        expected = np.full(8, expected_sum, dtype=np.float16)
        np.testing.assert_allclose(
            result.astype(np.float32),
            expected.astype(np.float32),
            rtol=1e-3,
            err_msg=f"全1权重: 每个输出应等于输入之和 ({expected_sum})"
        )

    def test_mac_sparse_single_row(self):
        """稀疏权重: 仅第 0 行非零, 其余行应输出零"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        weights = np.zeros((1, 8, 8), dtype=np.float16)
        weights[0, 0, :] = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],
                                    dtype=np.float16)
        activations = np.ones((1, 8), dtype=np.float16)

        result = mac.compute(weights, activations, k_count=1)
        # 第 0 行: 权重行 [1..8] × 全1激活 = sum(1..8) = 36
        assert abs(float(result[0]) - 36.0) < 0.5, (
            f"第 0 行期望 36.0, 实际 {result[0]}"
        )
        # 其余行: 全零权重 → 输出应为零
        np.testing.assert_allclose(
            result[1:].astype(np.float32),
            np.zeros(7, dtype=np.float32),
            atol=1e-6,
            err_msg="稀疏权重: 非零行以外输出应为零"
        )

    def test_mac_large_values(self):
        """接近 FP16 极值的大数: 验证不溢出"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        # FP16 最大值约 65504, 使用 ±1000 级别的值
        rng = np.random.default_rng(100)
        weights = (rng.choice([-1, 1], size=(1, 8, 8)) *
                   rng.uniform(500, 1000, size=(1, 8, 8))).astype(np.float16)
        activations = np.array([0.1, -0.1, 0.1, -0.1, 0.1, -0.1, 0.1, -0.1],
                               dtype=np.float16).reshape(1, 8)

        result = mac.compute(weights, activations, k_count=1)
        # 验证不含 NaN/Inf
        assert not np.any(np.isnan(result)), f"大值测试出现 NaN: {result}"
        assert not np.any(np.isinf(result)), f"大值测试出现 Inf: {result}"

        # 验证与 FP32 参考值的一致性
        expected = (weights.reshape(8, 8).astype(np.float32) @
                    activations.reshape(8).astype(np.float32)).astype(np.float16)
        sim = cosine_similarity(result, expected)
        assert sim > 0.99, f"大值测试精度不足, cosine_sim={sim:.4f}"

    def test_mac_small_values(self):
        """接近零的小数: 验证精度不丢失"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        # 使用约 0.001 级别的小值
        weights = (np.ones((1, 8, 8)) * 0.001).astype(np.float16)
        activations = (np.ones((1, 8)) * 0.001).astype(np.float16)

        result = mac.compute(weights, activations, k_count=1)
        # 每行: sum(0.001 * 0.001 * 8) = 8e-6, FP16 可表示的最小正数约 6e-8
        expected = (weights.reshape(8, 8).astype(np.float32) @
                    activations.reshape(8).astype(np.float32)).astype(np.float16)

        # 小值场景使用 allclose 而非余弦相似度 (余弦在全值相近时不敏感)
        np.testing.assert_allclose(
            result.astype(np.float32),
            expected.astype(np.float32),
            rtol=1e-2,
            err_msg="小值测试: 精度偏差过大"
        )

    def test_mac_multi_k_accumulation(self):
        """多 K 块累加: k=4, 验证 FP32 累加器跨块累加正确"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        rng = np.random.default_rng(77)
        k_count = 4
        weights = rng.standard_normal((k_count, 8, 8)).astype(np.float16)
        activations = rng.standard_normal((k_count, 8)).astype(np.float16)

        result = mac.compute(weights, activations, k_count=k_count)

        # FP32 参考计算
        expected_fp32 = np.zeros(8, dtype=np.float32)
        for k in range(k_count):
            w = weights[k].astype(np.float32)
            a = activations[k].astype(np.float32)
            expected_fp32 += w @ a
        expected = expected_fp32.astype(np.float16)

        sim = cosine_similarity(result, expected)
        assert sim > 0.999, (
            f"多K累加精度不足, cosine_sim={sim:.6f}, "
            f"result={result}, expected={expected}"
        )

    def test_mac_fp16_precision_vs_fp32(self):
        """FP16 MAC vs FP32 参考: 验证余弦相似度 > 0.99"""
        mac = MacArray()
        mac.configure(0b00010)  # FP16

        rng = np.random.default_rng(2024)
        weights = rng.standard_normal((1, 8, 8)).astype(np.float16)
        activations = rng.standard_normal((1, 8)).astype(np.float16)

        result = mac.compute(weights, activations, k_count=1)

        # 纯 FP32 参考 (不经过 FP16 截断)
        ref_fp32 = (weights.reshape(8, 8).astype(np.float32) @
                    activations.reshape(8).astype(np.float32))

        sim = cosine_similarity(result.astype(np.float32), ref_fp32)
        assert sim > 0.99, (
            f"FP16 MAC vs FP32 参考余弦相似度不足: {sim:.6f}"
        )
        # 同时验证相对误差在合理范围内
        np.testing.assert_allclose(
            result.astype(np.float32),
            ref_fp32.astype(np.float32),
            rtol=5e-3,
            err_msg="FP16 MAC vs FP32 参考相对误差过大"
        )


# ===========================================================================
# Tile 集成测试
# ===========================================================================

class TestTileGemmExtended:
    """Tile 级 GEMM 扩展测试: 64 PLLU 微程序 GEMM"""

    def test_tile_gemm_identity(self):
        """64 PLLU 全部使用单位矩阵权重: 输出应等于输入"""
        rng = np.random.default_rng(500)

        weights_list = [np.eye(8, dtype=np.float16) for _ in range(64)]
        activations_list = [rng.standard_normal(8).astype(np.float16)
                            for _ in range(64)]

        results, expected = _run_tile_gemm(weights_list, activations_list)

        for i in range(64):
            np.testing.assert_allclose(
                results[i].astype(np.float32),
                activations_list[i].astype(np.float32),
                rtol=1e-3,
                err_msg=f"PLLU {i}: 单位矩阵权重, 输出应等于输入"
            )

    def test_tile_gemm_uniform(self):
        """64 PLLU 使用相同的随机权重: 同一输入应产生相同结果"""
        rng = np.random.default_rng(600)
        shared_weight = rng.standard_normal((8, 8)).astype(np.float16)
        shared_activation = rng.standard_normal(8).astype(np.float16)

        weights_list = [shared_weight.copy() for _ in range(64)]
        activations_list = [shared_activation.copy() for _ in range(64)]

        results, expected = _run_tile_gemm(weights_list, activations_list)

        # 所有 PLLU 应产生相同结果
        for i in range(1, 64):
            np.testing.assert_array_equal(
                results[0], results[i],
                err_msg=f"PLLU 0 vs PLLU {i}: 相同权重和输入应产生完全相同的结果"
            )

        # 验证与预期一致
        sim = cosine_similarity(results[0], expected[0])
        assert sim > 0.99, f"统一权重测试精度不足, cosine_sim={sim:.4f}"

    def test_tile_gemm_deterministic(self):
        """相同种子运行两次: 结果应完全一致"""
        seed = 700

        def run_once():
            rng = np.random.default_rng(seed)
            weights_list = [rng.standard_normal((8, 8)).astype(np.float16)
                            for _ in range(64)]
            activations_list = [rng.standard_normal(8).astype(np.float16)
                                for _ in range(64)]
            results, _ = _run_tile_gemm(weights_list, activations_list)
            return results

        results_a = run_once()
        results_b = run_once()

        for i in range(64):
            np.testing.assert_array_equal(
                results_a[i], results_b[i],
                err_msg=f"PLLU {i}: 两次运行结果不一致, 确定性测试失败"
            )

    def test_tile_gemm_large_activation(self):
        """大激活值: 使用接近 FP16 极限的值, 验证无 NaN/Inf"""
        rng = np.random.default_rng(800)

        # 权重用小值 (±0.01) 避免乘积溢出, 激活用大值 (±500)
        weights_list = [(rng.standard_normal((8, 8)) * 0.01).astype(np.float16)
                        for _ in range(64)]
        activations_list = [(rng.standard_normal(8) * 500.0).astype(np.float16)
                            for _ in range(64)]

        results, expected = _run_tile_gemm(weights_list, activations_list)

        for i in range(64):
            assert not np.any(np.isnan(results[i])), (
                f"PLLU {i}: 大激活测试出现 NaN, result={results[i]}"
            )
            assert not np.any(np.isinf(results[i])), (
                f"PLLU {i}: 大激活测试出现 Inf, result={results[i]}"
            )
            sim = cosine_similarity(results[i], expected[i])
            assert sim > 0.99, (
                f"PLLU {i}: 大激活测试精度不足, cosine_sim={sim:.4f}"
            )

    def test_tile_gemm_small_activation(self):
        """极小激活值: 使用接近零的值, 验证精度保持"""
        rng = np.random.default_rng(900)

        weights_list = [rng.standard_normal((8, 8)).astype(np.float16)
                        for _ in range(64)]
        # 激活值在 0.001 量级
        activations_list = [(rng.standard_normal(8) * 0.001).astype(np.float16)
                            for _ in range(64)]

        results, expected = _run_tile_gemm(weights_list, activations_list)

        for i in range(64):
            assert not np.any(np.isnan(results[i])), (
                f"PLLU {i}: 小激活测试出现 NaN"
            )
            # 小值测试: 检查余弦相似度 (小值相对误差可能较大, 但方向应一致)
            # 当预期值全零或极小时余弦可能不稳定, 跳过
            if np.linalg.norm(expected[i]) > 1e-6:
                sim = cosine_similarity(results[i], expected[i])
                assert sim > 0.95, (
                    f"PLLU {i}: 小激活测试精度不足, cosine_sim={sim:.4f}, "
                    f"result={results[i]}, expected={expected[i]}"
                )
