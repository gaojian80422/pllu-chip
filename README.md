# PLLU-T1 AI Inference Accelerator Chip

A programmable AI inference accelerator optimized for MoE (Mixture of Experts) LLM models.

## Key Specs

| Parameter | Value |
|-----------|-------|
| Process | 28nm |
| PLLUs | 64 (8×8 Mesh) |
| Clock | 500 MHz |
| Compute | W4A4: 16.4 TOPS |
| DRAM | 4× LPDDR5-6400, 87 GB/s |
| Power | 5.8W |
| Host Interface | GbE |

## Quick Start

```bash
pip install -e ".[dev]"
pytest sim/test/ -v
```

## License

Proprietary. All rights reserved.
