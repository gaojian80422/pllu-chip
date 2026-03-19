"""Barrier同步单元测试"""
import pytest
from sim.barrier import BarrierUnit


class TestBarrierBasic:
    def test_create(self):
        bu = BarrierUnit(num_pllus=4)
        assert bu.num_pllus == 4
        assert not bu.is_waiting(0)

    def test_arrive_single(self):
        bu = BarrierUnit(num_pllus=4)
        bu.arrive(0, imm=0)
        assert bu.is_waiting(0)
        assert not bu.is_released()

    def test_all_arrive_triggers_countdown(self):
        bu = BarrierUnit(num_pllus=4)
        for i in range(4):
            bu.arrive(i, imm=0)
        assert bu.release_countdown == 6
        assert not bu.is_released()

    def test_release_after_6_ticks(self):
        bu = BarrierUnit(num_pllus=4)
        for i in range(4):
            bu.arrive(i, imm=0)
        for _ in range(5):
            bu.tick()
            assert not bu.is_released()
        bu.tick()
        assert bu.is_released()
        for i in range(4):
            assert not bu.is_waiting(i)

    def test_stall_counter(self):
        bu = BarrierUnit(num_pllus=2)
        bu.arrive(0, imm=0)
        for _ in range(3):
            bu.tick()
        assert bu.get_stall_count(0) == 3


class TestBarrierGroup:
    def test_group_barrier_mask(self):
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b00001111)
        for i in range(4):
            bu.arrive(i, imm=1)
        assert bu.release_countdown == 6

    def test_group_non_participant_ignored(self):
        bu = BarrierUnit(num_pllus=8)
        bu.set_barrier_mask(0b00000011)
        bu.arrive(0, imm=1)
        bu.arrive(1, imm=1)
        assert bu.release_countdown == 6


class TestBarrierTimeout:
    def test_timeout_triggers_error(self):
        bu = BarrierUnit(num_pllus=4, timeout_threshold=100)
        bu.arrive(0, imm=0)
        bu.arrive(1, imm=0)
        for _ in range(100):
            bu.tick()
        assert bu.error_barrier_timeout is True
        assert bu.is_released()

    def test_no_timeout_before_threshold(self):
        bu = BarrierUnit(num_pllus=4, timeout_threshold=100)
        bu.arrive(0, imm=0)
        for _ in range(99):
            bu.tick()
        assert bu.error_barrier_timeout is False


class TestBarrier64:
    def test_64_global_barrier(self):
        bu = BarrierUnit(num_pllus=64)
        for i in range(64):
            bu.arrive(i, imm=0)
        assert bu.release_countdown == 6
        for _ in range(6):
            bu.tick()
        assert bu.is_released()

    def test_64_group_barrier(self):
        bu = BarrierUnit(num_pllus=64)
        bu.set_barrier_mask((1 << 16) - 1)
        for i in range(16):
            bu.arrive(i, imm=1)
        assert bu.release_countdown == 6
        for _ in range(6):
            bu.tick()
        assert bu.is_released()
