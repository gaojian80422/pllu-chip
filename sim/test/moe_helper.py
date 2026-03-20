"""MoE 端到端测试基础设施

参数化配置、L2 地址布局、numpy 参考模型、Tile 仿真驱动。
扩展点: batch_size / quant_type / num_layers 可后续添加。
"""
import math
from dataclasses import dataclass
import numpy as np
from sim.isa import Opcode, Instruction, encode
from sim.lut import make_silu_table
from sim.tile import Tile


# ---------- numpy 参考工具函数 ----------

def cosine_similarity(a: np.ndarray, b: np.ndarray) -> float:
    a, b = a.flatten().astype(float), b.flatten().astype(float)
    return float(np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-10))


def _numpy_silu(x: np.ndarray) -> np.ndarray:
    x32 = x.astype(np.float32)
    return (x32 / (1.0 + np.exp(-x32))).astype(np.float16)


def _numpy_softmax(x: np.ndarray) -> np.ndarray:
    x32 = x.astype(np.float32)
    e = np.exp(x32 - np.max(x32))
    return (e / np.sum(e)).astype(np.float16)


# ---------- 配置 ----------

@dataclass
class MoEConfig:
    num_experts: int
    top_k: int
    hidden_dim: int
    ffn_dim: int
    router_pllu: int
    expert_pllus: list[int]
    combiner_pllu: int


# ---------- L2 地址布局 ----------

class MoEL2Layout:
    SLOT = 16

    def __init__(self, config: MoEConfig, base_slot: int = 256):
        self.cfg = config
        self.base = base_slot * self.SLOT
        h_slots = config.hidden_dim // 8
        self._expert_stride = h_slots * self.SLOT
        E = config.num_experts
        self._scores_off = 64 * self.SLOT
        self._topk_ids_off = 128 * self.SLOT
        self._topk_scores_off = 129 * self.SLOT
        self._expert_base_off = 256 * self.SLOT
        self._expert_out_base_off = self._expert_base_off + E * self._expert_stride
        self._combine_off = self._expert_out_base_off + E * self._expert_stride

    def hidden_addr(self) -> int:
        return self.base

    def scores_addr(self) -> int:
        return self.base + self._scores_off

    def topk_ids_addr(self) -> int:
        return self.base + self._topk_ids_off

    def topk_scores_addr(self) -> int:
        return self.base + self._topk_scores_off

    def expert_input_addr(self, expert_id: int) -> int:
        return self.base + self._expert_base_off + expert_id * self._expert_stride

    def expert_output_addr(self, expert_id: int) -> int:
        return self.base + self._expert_out_base_off + expert_id * self._expert_stride

    def combine_output_addr(self) -> int:
        return self.base + self._combine_off


# ---------- 权重 ----------

@dataclass
class MoEWeights:
    w_router: np.ndarray
    w_gate: list[np.ndarray]
    w_up: list[np.ndarray]
    w_down: list[np.ndarray]

    @staticmethod
    def random(config: MoEConfig, seed: int = 2026) -> 'MoEWeights':
        rng = np.random.RandomState(seed)
        E, H, F = config.num_experts, config.hidden_dim, config.ffn_dim
        return MoEWeights(
            w_router=(rng.randn(E, H) * 0.3).astype(np.float16),
            w_gate=[(rng.randn(F, H) * 0.3).astype(np.float16) for _ in range(E)],
            w_up=[(rng.randn(F, H) * 0.3).astype(np.float16) for _ in range(E)],
            w_down=[(rng.randn(H, F) * 0.3).astype(np.float16) for _ in range(E)],
        )


# ---------- numpy 参考模型 ----------

class MoEReference:
    def __init__(self, config: MoEConfig, weights: MoEWeights):
        self.cfg = config
        self.w = weights

    def router(self, hidden: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        h32 = hidden.astype(np.float32)
        scores = (self.w.w_router.astype(np.float32) @ h32).astype(np.float16)
        probs = _numpy_softmax(scores)
        k = self.cfg.top_k
        top_ids = np.argsort(-probs.astype(np.float32))[:k]
        top_scores = probs[top_ids]
        s = np.sum(top_scores.astype(np.float32))
        if s > 0:
            top_scores = (top_scores.astype(np.float32) / s).astype(np.float16)
        return top_ids.astype(np.int16), top_scores

    def expert_ffn(self, expert_id: int, hidden: np.ndarray) -> np.ndarray:
        h32 = hidden.astype(np.float32)
        gate = (self.w.w_gate[expert_id].astype(np.float32) @ h32).astype(np.float16)
        up = (self.w.w_up[expert_id].astype(np.float32) @ h32).astype(np.float16)
        act = _numpy_silu(gate)
        inter = (act.astype(np.float32) * up.astype(np.float32)).astype(np.float16)
        return (self.w.w_down[expert_id].astype(np.float32)
                @ inter.astype(np.float32)).astype(np.float16)

    def combine(self, expert_outputs: list[np.ndarray],
                scores: np.ndarray) -> np.ndarray:
        result = np.zeros(self.cfg.hidden_dim, dtype=np.float32)
        for out, s in zip(expert_outputs, scores):
            result += float(s) * out.astype(np.float32)
        return result.astype(np.float16)

    def full_moe_layer(self, hidden: np.ndarray) -> np.ndarray:
        ids, scores = self.router(hidden)
        outputs = [self.expert_ffn(int(eid), hidden) for eid in ids]
        return self.combine(outputs, scores)
