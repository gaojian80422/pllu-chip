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
