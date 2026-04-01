"""Input refresh barrier 功能测试。"""

import numpy as np

from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode

import pytest
pytestmark = pytest.mark.smoke


def test_barrier_release_refreshes_l2_input_broadcast():
    """special barrier release 后应把各 PLLU 的本地 shard gather 到 L2 input_base。"""
    tile = Tile(rows=1, cols=2)
    tile.configure_input_refresh(vector_dims={4}, src_addr=0x0000, l2_base=0x000000)

    tile.pllus[0].l1.write_block(0x0000, np.array([1.0, 2.0], dtype=np.float16).tobytes())
    tile.pllus[1].l1.write_block(0x0000, np.array([3.0, 4.0], dtype=np.float16).tobytes())

    program = [
        encode(Instruction(Opcode.BARRIER, imm=4)),
        encode(Instruction(Opcode.HALT)),
    ]
    tile.load_program(program)
    tile.write_pllu_ids()
    cycles = tile.run(max_cycles=100)

    gathered = np.frombuffer(tile.l2.read_block(0x000000, 8), dtype=np.float16).copy()
    np.testing.assert_array_equal(gathered, np.array([1.0, 2.0, 3.0, 4.0], dtype=np.float16))
    assert cycles > 0
