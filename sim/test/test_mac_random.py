"""MAC Array 三精度随机矩阵测试"""
import pytest
import numpy as np
from sim.mac import MacArray, MacMode


MODES = [MacMode.W4A4, MacMode.W4A8, MacMode.FP16]
# imm encoding: mode | (0 << 2) | (1 << 4) for dequant output
MODE_IMM = {MacMode.W4A4: 0b10000, MacMode.W4A8: 0b10001, MacMode.FP16: 0b00010}


def _random_mac_inputs(rng, mode, k):
    """根据模式生成随机权重和激活"""
    if mode == MacMode.W4A4:
        w = rng.integers(-8, 8, size=(k, 8, 8)).astype(np.int8)
        a = rng.integers(-8, 8, size=(k, 8)).astype(np.int8)
    elif mode == MacMode.W4A8:
        w = rng.integers(-8, 8, size=(k, 8, 8)).astype(np.int8)
        a = rng.integers(-128, 128, size=(k, 8)).astype(np.int8)
    else:
        w = rng.standard_normal(size=(k, 8, 8)).astype(np.float16)
        a = rng.standard_normal(size=(k, 8)).astype(np.float16)
    return w, a


@pytest.mark.nightly
def test_mac_random_all_modes(rng, rounds, cov):
    """随机模式×随机K×N轮, 验证shape和有限性"""
    for _ in range(rounds):
        mode = MODES[int(rng.integers(0, len(MODES)))]
        k = int(rng.integers(1, 5))  # 1-4
        w, a = _random_mac_inputs(rng, mode, k)

        mac = MacArray()
        mac.configure(MODE_IMM[mode])

        if mode != MacMode.FP16:
            # INT模式下设置随机scale用于dequant
            scales = rng.standard_normal(8).astype(np.float16)
            # 避免scale中出现inf/nan
            scales = np.where(np.isfinite(scales), scales, np.float16(1.0))
            mac.set_scales(scales)

        result = mac.compute(w, a, k_count=k)

        assert result.shape == (8,), f"shape应为(8,), 实际{result.shape}"
        assert np.all(np.isfinite(result)), f"结果含非有限值: {result}"

        cov.hit("mac_mode", mode.name)


@pytest.mark.smoke

def test_mac_one_per_mode(rng, cov):
    """每种模式各一次, 快速回归"""
    for mode in MODES:
        k = 2
        w, a = _random_mac_inputs(rng, mode, k)

        mac = MacArray()
        mac.configure(MODE_IMM[mode])

        if mode != MacMode.FP16:
            scales = np.ones(8, dtype=np.float16)
            mac.set_scales(scales)

        result = mac.compute(w, a, k_count=k)

        assert result.shape == (8,), f"shape应为(8,), 实际{result.shape}"
        assert np.all(np.isfinite(result)), f"结果含非有限值: {result}"

        cov.hit("mac_mode", mode.name)


@pytest.mark.nightly
def test_mac_numerical_accuracy(rng, rounds, cov):
    """MAC 数值精度测试: 三种精度模式 vs numpy 参考值

    对每种 MacMode 创建 MacArray 并用随机输入验证:
    - 输出 shape=(8,) 且所有值有限
    - 相对误差 rtol=1e-2（FP16 精度限制）
    """
    for mode in MODES:
        k = int(rng.integers(1, 4))  # 1-3
        w, a = _random_mac_inputs(rng, mode, k)

        mac = MacArray()
        mac.configure(MODE_IMM[mode])

        if mode == MacMode.W4A4:
            scales = np.ones(8, dtype=np.float16)
            mac.set_scales(scales)
            result = mac.compute(w, a, k_count=k)

            # numpy 参考: INT32 矩阵乘 × scale → FP16
            ref_accum = np.zeros(8, dtype=np.int32)
            for ki in range(k):
                ref_accum += w[ki].astype(np.int32) @ a[ki].astype(np.int32)
            ref = np.clip(ref_accum.astype(np.float32) *
                          scales.astype(np.float32), -65504.0, 65504.0).astype(np.float16)

        elif mode == MacMode.W4A8:
            scales = np.ones(8, dtype=np.float16)
            mac.set_scales(scales)
            result = mac.compute(w, a, k_count=k)

            ref_accum = np.zeros(8, dtype=np.int32)
            for ki in range(k):
                ref_accum += w[ki].astype(np.int32) @ a[ki].astype(np.int32)
            ref = np.clip(ref_accum.astype(np.float32) *
                          scales.astype(np.float32), -65504.0, 65504.0).astype(np.float16)

        else:  # FP16
            result = mac.compute(w, a, k_count=k)

            # FP16 模式: FP32 累加
            w_f32 = w.astype(np.float32).reshape(k, 8, 8)
            a_f32 = a.astype(np.float32).reshape(k, 8, 1)
            partial = np.matmul(w_f32, a_f32).reshape(k, 8).sum(axis=0)
            ref = np.clip(partial, -65504.0, 65504.0).astype(np.float16)

        assert result.shape == (8,), \
            f"{mode.name}: shape 应为 (8,), 实际 {result.shape}"
        assert np.all(np.isfinite(result)), \
            f"{mode.name}: 结果含非有限值 {result}"

        # 数值精度验证 rtol=1e-2
        res_f32 = result.astype(np.float32)
        ref_f32 = ref.astype(np.float32)
        abs_diff = np.abs(res_f32 - ref_f32)
        denom = np.maximum(np.abs(ref_f32), 1.0)
        rel_diff = abs_diff / denom
        assert np.all(rel_diff <= 1e-2), \
            f"{mode.name}: 数值误差超限\n" \
            f"  result={result}\n  ref={ref}\n  rel_diff={rel_diff}"

        cov.hit("mac_mode", mode.name)
