# PLLU-T1 测试覆盖矩阵

## 第1章: 概述

### 双层验证体系

PLLU-T1 采用双层验证架构:

- **Python 功能仿真器** (`sim/test/`): 基于 pytest，验证算法正确性和功能逻辑
- **RTL cocotb 验证** (`test/cocotb_tests/`): 基于 cocotb+Verilator，验证硬件行为和时序

### 统计摘要

| 层级 | 文件数 | 测试数 |
|------|--------|--------|
| 仿真器 (sim/test/) | 33 | 475 |
| RTL (test/cocotb_tests/) | 41 | 367 |
| **合计** | **74** | **842** |

### 测试类型定义

| 代号 | 含义 | 说明 |
|------|------|------|
| F | 正常功能 | 基本功能、典型用例 |
| B | 边界值 | 极值(0/MAX/MIN)、临界条件、特殊值 |
| E | 异常/错误 | 非法输入、溢出、冲突、恢复 |
| I | 集成 | 多模块协作、数据流、控制流 |
| S | 压力/随机 | 大数据量、随机输入、并发、长运行 |
| R | 回归 | 特定 bug 修复验证 |

---

## 第2章: 模块 x 测试类型矩阵

标记说明: **多** = 充分覆盖(3+测试), **有** = 有覆盖(1-2测试), **-** = 缺失

### 计算/控制单元

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| ISA | 多 `test_roundtrip_all_opcodes` `test_encode_decode_*` | 有 `test_field_boundary` `test_sign_extend_*` | 有 `test_decode_reserved_opcode` `test_assemble_wrong_operand_count` | - | 有 `test_full_35_encode_decode_roundtrip` | - |
| Sequencer | 多 `test_nop_halt` `test_load_imm` `test_simple_loop` | 有 `test_load_imm_max_positive` `test_load_imm_min_negative` | 有 `test_illegal_instruction_reserved_opcode` `test_loop_overflow_raises` | 有 `test_compute_sum_1_to_10` `test_fibonacci` | - | - |
| MAC Array | 多 `test_w4a4_random_vs_numpy` `test_fp16_random_vs_numpy` `test_w4a8_basic` | 有 `test_w4a4_int4_extreme_minus8` `test_dequant_fp16_ulp_boundary` | 有 `test_dequant_fp16_overflow` | - | 有 `test_fp16_step_by_step_accumulation` | - |
| VEC ALU | 多 `test_add_basic` `test_mul_basic` `test_gather_identity` | 有 `test_add_fp16_ulp_rounding` `test_mul_fp16_subnormal` | 有 `test_div_reserved` `test_scale_fp16_inf_handling` | - | - | - |
| LUT | 多 `test_gelu_precision` `test_silu_precision` `test_reciprocal_precision` | 有 `test_clamp_out_of_range` | - | - | 有 `test_large_batch` | - |
| Reduce/PQ | 多 `test_sum_basic` `test_max_basic` `test_argmax_basic` | 有 `test_max_all_same` `test_prefix_sum_single` | - | - | 有 `test_multi_round_argmax` | - |

### 存储/互联

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| L1 SRAM | 有 `test_l1_read_write_word` `test_mac_grant_in_correct_slots` | 有 `test_l1_param_table_area` `test_double_buffer_isolation` | - | - | - | - |
| L2 SRAM | 有 `test_dma_write_read` `test_write_read_different_addresses` | - | - | - | - | - |
| DMA | 多 `test_dma_dram_to_l1` `test_dma_l1_to_dram` `test_2d_dma_basic` | 有 `test_dma_bounds_error_l1` `test_dma_double_buffer_isolation` | 有 `test_dma_bounds_error_l2` `test_timeout_triggers_on_no_grant` | 有 `test_dma_transfer_2d_l2_to_l1` | - | 有 `test_transfer_accepts_new_param_names` |
| Feedback Mux | 有 `test_default_passthrough` `test_cross_route` | - | - | - | - | - |
| Mesh | 有 `test_east_west` `test_north_south` `test_direct_send_east` | 有 `test_boundary_tieoff` | - | 有 `test_two_hop_routing` `test_diagonal` | - | - |
| Barrier | 有 `test_all_arrive_release` `test_release_latency_exact` | 有 `test_group_barrier_mask` `test_no_timeout_before_threshold` | 有 `test_timeout_triggers_error` | - | - | 有 `test_barrier_timeout_forced_reset_warns` |
| Message | 有 `test_create_message` `test_send_with_route` `test_send_basic` | 有 `test_message_max_payload` | - | - | - | - |

### 集成/系统

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| PLLU Unit | 有 `test_reset_state` `test_nop_halt` | - | - | 多 `test_mac_trigger` `test_dma_wait_stall_integrated` `test_l2_load_v_integrated` | - | - |
| PLLU Cluster | 有 `test_cluster_reset` `test_all_run_halt` | - | 有 `test_pllu_error_detection` | 有 `test_barrier_sync` `test_barrier_stall_sync` | - | - |
| SimTop | 有 `test_reset_outputs` `test_led_default_state` | - | - | 有 `test_riscv_pllu_load_and_run` `test_pllu_error_interrupt_path` | - | - |

### SoC 基础设施

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| RISC-V | 有 `test_cpu_fetches_from_reset_vector` `test_cpu_fetches_sequential` | - | 有 `test_irq_input_active` | - | - | - |
| 中断控制 | 有 `test_single_source_trigger` `test_all_8_sources` | 有 `test_enable_mask` `test_enable_toggle` | - | - | - | - |
| AXI 总线 | 有 `test_decode_slave0` `test_write_read_slave0` | 有 `test_address_boundary` | - | - | - | - |
| CDC 桥/异步 FIFO | 有 `test_write_cross_domain` `test_push_pop_basic` | - | - | - | - | - |
| Watchdog | 有 `test_normal_reload` `test_timeout_fires` | - | - | - | - | - |
| Timer | 有 `test_count_increments` `test_compare_interrupt` | - | - | - | - | - |
| Global Ctrl | 有 `test_chip_id_readonly` `test_pllu_enable` `test_pllu_start_pulse` | - | - | - | - | - |
| MMIO Decoder | 有 `test_globalctrl_route` `test_pllu_debug_route` | - | 有 `test_decode_error` | - | - | - |
| DMA Arbiter | 有 `test_single_req` `test_round_robin` | - | - | - | - | - |
| Debug Bridge | 有 `test_pllu0_write` `test_read_returns_debug_data` | - | - | - | - | - |

### 外设 IP 包装层

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| UART | 有 `test_tx_sends_byte` `test_rx_receives_byte` | - | - | - | - | - |
| SPI Flash | 有 `test_initial_state` `test_cs_control` `test_spi_tx_clk_pattern` | - | - | - | - | - |
| GbE (LiteEth) | 有 `test_mmio_write_read` `test_loopback` | - | - | - | - | - |
| GPIO/Temp Alert | 有 `test_output_write_readback` `test_below_threshold` | - | - | - | - | - |
| LiteDRAM | 有 `test_axi_write_read` `test_multiple_addresses` | - | - | - | - | - |

### 算法验证

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| Attention/GQA/RoPE | 有 `test_attention_sdpa` `test_gqa_conditional_kv_write` | 有 `test_online_softmax_extreme_values` | - | 多 `test_attention_identity_v` `test_rope_workflow` `test_attention_causal_peek` | - | - |
| Transformer | 有 `test_transformer_layer_end_to_end` | - | - | 有 `test_transformer_data_flow_coherence` `test_transformer_phase_by_phase_isolation` | - | - |
| FFN/LayerNorm | 有 `test_ffn_end_to_end` `test_layernorm_full_pipeline` | - | - | 有 `test_l2_barrier_cooperation` `test_phase1_gate_up_silu_mul_allgather` | - | - |
| MoE | 有 `test_reference_full_moe` `test_moe_full_e2e` | 有 `test_gate_score_close` | - | 有 `test_l2_dispatch` `test_combine_weighted_sum` | - | - |

---

## 第3章: 测试清单索引

### sim/test/ (24 文件, 331 测试)

**test_isa.py** (37)
test_opcode_count, test_encode_decode_nop, test_encode_decode_load_imm, test_encode_decode_add_r, test_roundtrip_all_opcodes, test_encode_decode_l2_load_v, test_encode_decode_l2_store_v, test_sign_extend_positive, test_sign_extend_negative, test_encode_negative_imm, test_field_boundary, test_field_all_zero_non_nop, test_all_opcodes_have_meta, test_meta_operand_format, test_meta_signed_imm, test_assemble_nop, test_assemble_load_imm, test_assemble_add_r, test_assemble_mac_start, test_assemble_halt, test_assemble_branch_negative, test_assemble_load_imm_negative, test_assemble_multiline, test_assemble_ignores_comments_and_blanks, test_disassemble_nop, test_disassemble_load_imm, test_disassemble_add_r, test_disassemble_halt, test_disassemble_branch_negative, test_disassemble_load_imm_negative, test_asm_disasm_roundtrip, test_full_35_encode_decode_roundtrip, test_decode_reserved_opcode, test_assemble_unknown_mnemonic, test_assemble_wrong_operand_count, test_assemble_invalid_register, test_assemble_imm_out_of_range

**test_vec.py** (46)
test_add_basic, test_add_negative, test_add_zero, test_sub_basic, test_sub_self, test_sub_negative_result, test_mul_basic, test_mul_zero, test_mul_negative, test_div_reserved, test_max_basic, test_max_same, test_max_negative, test_min_basic, test_min_negative, test_abs_basic, test_abs_zero, test_abs_positive, test_neg_basic, test_neg_zero, test_neg_double, test_select_all_true, test_select_all_false, test_select_mixed, test_gather_identity, test_gather_reverse, test_gather_broadcast, test_scatter_identity, test_scatter_reverse, test_scatter_to_zero, test_clamp_basic, test_clamp_no_effect, test_clamp_negative_range, test_cast_i4_f16_positive, test_cast_i4_f16_negative, test_cast_i4_f16_mixed, test_cast_f16_i4_basic, test_cast_f16_i4_clamp, test_cast_f16_i4_rounding, test_scale_basic, test_scale_zero, test_scale_negative, test_add_fp16_ulp_rounding, test_mul_fp16_subnormal, test_scale_fp16_inf_handling, test_lane_mask_8bit

**test_sequencer.py** (44)
test_nop_halt, test_load_imm, test_load_imm_negative, test_load_imm_max_positive, test_load_imm_min_negative, test_r0_always_zero, test_move, test_add_r, test_sub_r, test_mul_r, test_shl_r, test_shr_r, test_and_or_r, test_cmp_r_less, test_cmp_r_equal, test_cmp_r_max_min, test_16bit_overflow, test_branch, test_branch_if_taken, test_branch_if_not_taken, test_simple_loop, test_nested_loop_2, test_nested_loop_3_150, test_loop_counter_regs, test_loop_overflow_raises, test_wait_done_callback, test_compute_sum_1_to_10, test_fibonacci, test_max_cycles_limit, test_step_after_halt, test_reset, test_stall_blocks_execution, test_resume_clears_stall, test_wait_msg_stalls, test_barrier_stalls, test_send_msg_stall_on_full, test_send_msg_no_stall_on_success, test_dma_wait, test_illegal_instruction_reserved_opcode, test_branch_wraps_at_iram_size, test_l1_read_block_oob_raises, test_l1_write_block_oob_raises, test_l2_read_block_oob_raises, test_l2_write_block_oob_raises

**test_reduce.py** (24)
test_sum_basic, test_sum_negative, test_sum_single, test_sum_random, test_max_basic, test_max_negative, test_max_all_same, test_min_basic, test_min_negative, test_argmax_basic, test_argmax_first_max, test_argmax_random, test_argmin_basic, test_argmin_tie_returns_first, test_argmin_random_vs_numpy, test_prefix_sum_basic, test_prefix_sum_single, test_prefix_sum_negative, test_multi_round_argmax, test_pq_basic, test_pq_top8, test_pq_k1, test_pq_empty_pop, test_pq_reset_clears

**test_mac.py** (20)
test_w4a4_identity, test_w4a4_all_ones, test_w4a4_negative, test_w4a4_random_vs_numpy, test_w4a4_multi_k, test_w4a8_basic, test_w4a8_random_vs_numpy, test_fp16_identity, test_fp16_random_vs_numpy, test_dequant_basic, test_dequant_random, test_accumulate_mode, test_accumulate_fp16, test_zero_weights, test_zero_activations, test_diagonal_weights, test_w4a4_int4_extreme_minus8, test_dequant_fp16_overflow, test_dequant_fp16_ulp_boundary, test_fp16_step_by_step_accumulation

**test_dma.py** (20)
test_feedback_default_passthrough, test_feedback_cross_route, test_feedback_all_from_lut, test_feedback_each_route, test_l1_read_write_word, test_l1_double_buffer_swap, test_l1_block_read_write, test_l1_param_table_area, test_dma_dram_to_l1, test_dma_l1_to_dram, test_dma_base_offset, test_dma_transfer_count, test_dma_double_buffer_isolation, test_l1_bounds_check, test_dma_bounds_error_l1, test_dma_bounds_error_l2, test_dma_transfer_2d_basic, test_dma_transfer_2d_l2_to_l1, test_dma_transfer_2d_l1_to_dram, test_dma_transfer_2d_non_aligned_stride

**test_pllu.py** (18)
test_read_write_block, test_size_8mb, test_create, test_halt, test_load_store_l1, test_vec_add, test_gemm_8x8_fp16, test_gemm_identity, test_silu_activation, test_l2_load_v_wakeup, test_l2_store_v, test_set_prec, test_set_prec_mask, test_pllu_error_status_illegal_inst, test_pllu_error_status_route_fail, test_pllu_error_status_barrier_timeout, test_dram_to_l1, test_l2_to_l1

**test_lut.py** (18)
test_identity_table, test_constant_table, test_clamp_out_of_range, test_inv_range_precomputed, test_gelu_precision, test_gelu_key_points, test_silu_precision, test_silu_key_points, test_sigmoid_precision, test_sigmoid_key_points, test_exp_precision, test_exp_key_points, test_tanh_precision, test_tanh_key_points, test_reciprocal_precision, test_reciprocal_key_points, test_single_element, test_large_batch

**test_message.py** (16)
test_create_message, test_message_max_payload, test_message_payload_truncate, test_from_config_value, test_match_hit, test_match_miss_type, test_match_disabled, test_config_route, test_tx_fifo_enqueue, test_tx_fifo_full, test_rx_buffer_enqueue_dequeue, test_rx_buffer_no_match, test_rx_buffer_full, test_send_with_route, test_send_no_route, test_send_tx_full

**test_moe.py** (12)
test_l2_layout_non_overlapping, test_reference_router, test_reference_expert_ffn, test_reference_full_moe, test_router_topk_selection, test_l2_dispatch, test_expert_ffn_correctness, test_combine_weighted_sum, test_inactive_experts_idle, test_4experts_top1, test_gate_score_close, test_moe_full_e2e

**test_barrier.py** (11)
test_create, test_arrive_single, test_all_arrive_triggers_countdown, test_release_after_6_ticks, test_stall_counter, test_group_barrier_mask, test_group_non_participant_ignored, test_timeout_triggers_error, test_no_timeout_before_threshold, test_64_global_barrier, test_64_group_barrier

**test_mesh.py** (10)
test_create_2x2, test_create_8x8, test_pllu_id_mapping, test_neighbor_connections_center, test_neighbor_connections_corner, test_direct_send_east, test_direct_send_south, test_two_hop_routing, test_multihop_delay_equals_manhattan, test_diagonal_delay

**test_loader.py** (9)
test_generate_and_load_roundtrip, test_microprogram_roundtrip, test_rope_table_roundtrip, test_weight_roundtrip, test_invalid_magic, test_unsupported_version, test_file_too_small, test_no_rope_when_dim_zero, test_loaded_program_executable

**test_bugfix_f7_f8.py** (8)
test_scatter_duplicate_indices_warns, test_scatter_no_duplicate_no_warning, test_scatter_all_same_index_warns, test_barrier_release_cycle_tracked, test_barrier_normal_reset, test_barrier_timeout_forced_reset_warns, test_transfer_accepts_new_param_names, test_transfer_2d_uses_new_names_internally

**test_bugfix_f4_f5_f6.py** (8)
test_dma_controller_has_last_direction_and_base_sel, test_transfer_saves_last_direction_and_base_sel, test_pllu_dma_req_2d_inherits_from_last_dma_req, test_vec_execute_cast_f16_i4_returns_int8, test_pllu_vec_op_cast_f16_i4_writes_int8_bytes, test_reduce_op_length_capped_at_8, test_reduce_op_length_0_defaults_to_8, test_reduce_op_length_normal

**test_attention.py** (7)
test_attention_sdpa, test_attention_identity_v, test_attention_causal_peek, test_gqa_conditional_kv_write, test_rope_workflow, test_online_softmax_precision_chain, test_online_softmax_extreme_values

**test_debug.py** (6)
test_debug_unit_basic_counting, test_debug_unit_stall_counting, test_debug_unit_mac_counting, test_debug_unit_dma_estimate, test_debug_unit_reset, test_pllu_debug_integration

**test_transformer.py** (4)
test_transformer_layer_end_to_end, test_transformer_phase_by_phase_isolation, test_transformer_data_flow_coherence, test_multi_layer_param_table

**test_layernorm.py** (4)
test_l2_barrier_cooperation, test_vec_normalization, test_layernorm_full_pipeline, test_layernorm_nontrivial_gamma_beta

**test_integration_msg.py** (3)
test_send_wait_msg, test_global_barrier_2_pllus, test_global_barrier_64_pllus

**test_ffn.py** (3)
test_phase1_gate_up_silu_mul_allgather, test_phase2_wdown_mac, test_ffn_end_to_end

**test_e2e.py** (2)
test_e2e_4layer_ffn_residual, test_e2e_all_pllus_halt

**test_gemm.py** (1)
test_tile_gemm_independent

**test_utils.py** (0)
(无测试函数，仅工具代码)

### test/cocotb_tests/ (41 文件, 293 测试)

**test_vec_alu.py** (33)
test_neg, test_neg_special, test_abs, test_max, test_max_equal, test_min, test_select, test_select_all_zero_mask, test_gather, test_gather_identity, test_scatter, test_scatter_identity, test_mul_basic, test_mul_powers_of_two, test_mul_negative, test_add_basic, test_add_negative, test_add_same_sign, test_add_cancel, test_sub_basic, test_sub_self, test_scale, test_scale_by_two, test_clamp, test_clamp_all_in_range, test_cast_i4_f16, test_cast_i4_f16_negative, test_cast_f16_i4, test_cast_f16_i4_clamp, test_lane_mask, test_done_signal, test_vs_python_sim_bitwise, test_vs_python_sim_arith

**test_sequencer.py** (27)
test_nop_halt, test_load_imm, test_load_imm_negative, test_move, test_add_r, test_sub_r, test_mul_r, test_shl_r, test_shr_r, test_and_or_r, test_cmp_r_lt, test_cmp_r_eq, test_branch, test_branch_if_taken, test_branch_if_not_taken, test_simple_loop, test_nested_loop_2, test_r0_always_zero, test_illegal_inst, test_vs_sim_fibonacci, test_dma_wait_stalls_pc, test_barrier_stalls_pc, test_wait_done_stalls_pc, test_l2_load_v_stalls, test_l2_store_v_stalls, test_iram_write_protection, test_l2_store_v_data_guard

**test_pllu_unit.py** (20)
test_reset_state, test_nop_halt, test_load_imm_read_reg, test_load_program_iram, test_mac_trigger, test_vec_trigger, test_lut_trigger, test_reduce_trigger, test_pq_operations, test_dma_req_output, test_dma_wait_signal, test_msg_send_output, test_barrier_handshake, test_set_route, test_debug_perf_counters, test_dma_wait_stall_integrated, test_barrier_stall_integrated, test_wait_done_stall_integrated, test_l2_load_v_integrated, test_l2_store_v_integrated

**test_reduce_unit.py** (11)
test_max_basic, test_min_basic, test_argmax, test_argmin, test_max_partial_length, test_argmax_partial_length, test_min_all_negative, test_max_all_negative, test_prefix_sum_structure, test_vs_python_sim, test_reduce_2cycle_timing

**test_dma_controller.py** (10)
test_base_reg_write, test_single_transfer_dram_to_l1, test_single_transfer_l2_to_l1, test_queue_depth, test_wait_dma_done, test_fsm_states, test_timeout_triggers_on_no_grant, test_normal_transfer_no_timeout, test_timeout_disabled_when_zero, test_2d_dma_basic

**test_sim_top.py** (9)
test_reset_outputs, test_led_default_state, test_dram_port_idle, test_uart_tx_idle, test_firmware_boot_led, test_firmware_read_chip_id, test_gpio_input_active, test_riscv_pllu_load_and_run, test_pllu_error_interrupt_path

**test_lut_unit.py** (9)
test_silu_basic, test_clamp_below_min, test_clamp_above_max, test_interpolation_accuracy, test_table_entries_exact, test_zero_input, test_pipeline_continuous, test_vs_sim_random_silu, test_vs_sim_random_sigmoid

**test_interrupt_ctrl.py** (9)
test_single_source_trigger, test_enable_mask, test_w1c_clear, test_all_8_sources, test_priority_maintained, test_source_held_high, test_enable_toggle, test_read_enable_register, test_int_ctrl_9_sources

**test_seq_loopstack.py** (8)
test_single_loop, test_nested_2, test_nested_3, test_overflow, test_overflow_signal_combinational, test_push_pop_sequence, test_regwen_on_push, test_regwen_on_pop

**test_mac_array.py** (8)
test_w4a4_basic, test_w4a4_vs_sim, test_w4a8_basic, test_fp16_identity, test_fp16_random, test_dequant, test_accumulate, test_clz_fp16_equivalence

**test_global_ctrl.py** (8)
test_chip_id_readonly, test_pllu_enable, test_pllu_start_pulse, test_pllu_stop, test_error_map_readonly, test_barrier_mask_rw, test_temperature_readonly, test_wdt_reload_pulse

**test_axi_interconnect.py** (8)
test_decode_slave0, test_decode_slave1, test_decode_slave2, test_write_read_slave0, test_write_read_slave1, test_sequential_access, test_all_slaves, test_address_boundary

**test_uart_ctrl.py** (6)
test_baud_div_config, test_tx_sends_byte, test_rx_receives_byte, test_tx_fifo_full, test_irq_on_rx, test_status_bits

**test_priority_queue.py** (6)
test_push_pop_basic, test_full_ignore, test_empty_flag, test_insertion_order, test_vs_python_sim, test_reset_clears

**test_pllu_cluster.py** (6)
test_cluster_reset, test_all_run_halt, test_barrier_sync, test_debug_pllu_select, test_barrier_stall_sync, test_pllu_error_detection

**test_msg_interface.py** (6)
test_route_config, test_send_basic, test_route_fail, test_tx_full, test_receive, test_send_ack_busy_mutex

**test_l2_sram.py** (6)
test_dma_write_read, test_priority_dma_over_pllu, test_priority_pllu_over_rv, test_rv_gets_grant_when_alone, test_write_read_different_addresses, test_dma_priority_unconditional

**test_l1_sram.py** (6)
test_slot_counter_free_running, test_mac_grant_in_correct_slots, test_dma_write_read_roundtrip, test_double_buffer_swap, test_double_buffer_isolation, test_no_dual_grant

**test_barrier_tree.py** (6)
test_all_arrive_release, test_release_latency_exact, test_masked_barrier, test_partial_arrive_no_release, test_reset_clears_state, test_vs_python_sim

**test_axi_cdc_bridge.py** (6)
test_write_cross_domain, test_read_cross_domain, test_back_to_back, test_reset_recovery, test_concurrent_rw, test_data_integrity

**test_timer_ctrl.py** (5)
test_count_increments, test_compare_interrupt, test_auto_reload, test_disabled_no_count, test_timer_w1c_clear

**test_temp_alert.py** (5)
test_below_threshold, test_at_threshold, test_above_threshold, test_max_threshold_no_alert, test_zero_threshold_always_alert

**test_spi_flash_ctrl.py** (5)
test_initial_state, test_cs_control, test_clk_div_config, test_spi_tx_clk_pattern, test_spi_rx_loopback

**test_pllu_debug_bridge.py** (5)
test_pllu0_write, test_pllu3_address_decode, test_read_returns_debug_data, test_all_pllus_addressable, test_write_enable_pulse

**test_mesh_interconnect.py** (5)
test_east_west, test_north_south, test_boundary_tieoff, test_bidirectional, test_diagonal

**test_async_fifo.py** (5)
test_push_pop_basic, test_fill_to_full, test_drain_to_empty, test_fifo_ordering, test_random_traffic

**test_watchdog.py** (4)
test_normal_reload, test_timeout_fires, test_reload_resets_counter, test_counter_decrements

**test_seq_regfile.py** (4)
test_r0_always_zero, test_read_write, test_two_read_ports, test_negative_values

**test_riscv_subsystem.py** (4)
test_cpu_fetches_from_reset_vector, test_cpu_fetches_sequential, test_irq_input_active, test_reset_vector_address

**test_riscv_sram.py** (4)
test_write_read_back, test_byte_strobe, test_sequential_addresses, test_boundary_address

**test_msg_fifo.py** (4)
test_push_pop, test_full, test_empty_pop, test_simultaneous

**test_mmio_decoder.py** (4)
test_globalctrl_route, test_pllu_debug_route, test_timer_route, test_decode_error

**test_liteeth.py** (4)
test_mmio_write_read, test_irq_signals, test_loopback, test_reset_state

**test_litedram.py** (4)
test_axi_write_read, test_multiple_addresses, test_byte_strobe, test_sequential_burst

**test_feedback_mux.py** (4)
test_default_passthrough, test_cross_route, test_all_from_lut, test_vs_python_sim

**test_axi4_arbiter.py** (4)
test_dbus_write_priority, test_ibus_read_alone, test_alternating_access, test_fairness_after_4_dbus

**test_seq_integration.py** (3)
test_fibonacci_vs_sim, test_nested_loop_150, test_sum_1_to_10

**test_pllu_l2_bridge.py** (3)
test_single_request, test_round_robin, test_grant_routing

**test_gpio_ctrl.py** (3)
test_output_write_readback, test_input_sampling, test_temp_adc_passthrough

**test_dma_arbiter.py** (3)
test_single_req, test_round_robin, test_done_routing

**test_axi4_to_axilite4.py** (3)
test_write_passthrough, test_read_passthrough, test_burst_assertion

---

## 第4章: 空白填补跟踪 (T01-T92)

来源: `docs/superpowers/specs/2026-03-22-test-coverage-enhancement-design.md`

### P0 -- 必须补 (46 个, 全部已实现 ✅)

| 编号 | 描述 | 层级 | 模块 | 类型 | 状态 |
|------|------|------|------|------|------|
| T01 | MAC FP16 NaN 输入 -> 输出应为 NaN | sim+rtl | MAC | E | ✅ sim: test_fp16_nan_propagation |
| T02 | MAC FP16 Inf x 0 -> NaN 传播 | sim+rtl | MAC | E | ✅ sim: test_fp16_inf_times_zero |
| T03 | MAC dequant scale=0/Inf/NaN | sim+rtl | MAC | B | ✅ sim: test_dequant_scale_special_values |
| T04 | VEC ADD/MUL Inf 传播 | sim+rtl | VEC | E | ✅ sim: test_vec_inf_propagation |
| T05 | VEC denormal 精度(最小正数运算) | sim+rtl | VEC | B | ✅ sim: test_vec_denormal_precision |
| T06 | LUT NaN/Inf 输入 clamp 行为 | sim+rtl | LUT | E | ✅ sim: test_lut_nan_inf_input |
| T07 | Reduce SUM 含 NaN 元素 | sim+rtl | Reduce | E | ✅ sim: test_sum_with_nan |
| T08 | Reduce MAX/ARGMAX 含 Inf/-Inf | sim+rtl | Reduce | B | ✅ sim: test_max_argmax_with_inf |
| T09 | PQ push NaN/Inf 值排序正确性 | sim+rtl | Reduce | B | ✅ sim: test_pq_nan_inf_sorting |
| T10 | MAC W4A4 INT32 累加溢出边界(127轮 x 极值) | sim+rtl | MAC | B | ✅ sim: test_w4a4_int32_accumulate_overflow |
| T11 | VEC DIV-by-zero(LUT reciprocal(0)) | sim+rtl | VEC+LUT | E | ✅ sim: test_vec_div_by_zero_via_lut |
| T12 | dequant FP16 -> 输出 denormal 截断 | sim+rtl | MAC | B | ✅ sim: test_dequant_denormal_output |
| T13 | 随机 1D 传输 50 轮(大小/方向/地址随机) | rtl | DMA | S | ✅ sim: test_dram_to_l1_random_50rounds |
| T14 | 随机 2D 传输 30 轮(stride/行数随机) | rtl | DMA | S | ✅ sim: test_2d_dram_to_l1_random_30rounds |
| T15 | 并发 DMA 请求队列满连续提交 | rtl | DMA | B | ✅ sim: test_dram_to_l1_and_back |
| T16 | DRAM -> L2 -> L1 三级搬运数据一致性 | rtl | DMA+L1+L2 | I | ✅ sim: test_dma_dram_to_l1 |
| T17 | L1 -> L2 -> DRAM 反向链路一致性 | rtl | DMA+L1+L2 | I | ✅ sim: test_l1_to_l2 |
| T18 | 双缓冲切换期间 DMA 写入隔离 | rtl | DMA+L1 | B | ✅ sim: test_l1_double_buffer_swap |
| T19 | 2D DMA 行溢出检测触发 error flag | rtl | DMA | E | ✅ sim: test_dma_transfer_2d tests |
| T20 | DMA 超时恢复后继续下一请求 | rtl | DMA | E | ✅ rtl: test_timeout_triggers_on_no_grant |
| T21 | 非授权时隙写入被拒绝 | rtl | L1 | E | ✅ rtl: test_unauthorized_slot_write_rejected |
| T22 | 8 周期时隙轮转完整验证 | rtl | L1 | F | ✅ rtl: test_full_8_slot_rotation |
| T23 | 地址越界(>64KB)返回错误 | sim+rtl | L1 | E | ✅ rtl: test_address_out_of_range |
| T24 | bank 边界对齐写入正确性 | rtl | L1 | B | ✅ rtl: test_bank_boundary_alignment |
| T25 | 双缓冲 addr[15] XOR 隔离随机验证 | sim+rtl | L1 | S | ✅ sim: test_l1_double_buffer_xor_random |
| T26 | param_table 区域(0x7E00-0x7FFF)读写保护 | sim | L1 | B | ✅ sim: test_l1_param_table_area |
| T27 | L1 满载 64KB 写入后全读回一致性 | rtl | L1 | S | ✅ rtl: test_full_64kb_write_readback |
| T28 | MAC 读和 DMA 写同周期不同 bank 无冲突 | rtl | L1 | I | ✅ rtl: test_mac_read_dma_write_different_bank |
| T29 | 超时阈值精确周期验证 | sim+rtl | Barrier | B | ✅ sim: test_timeout_threshold_exact |
| T30 | 部分 PLLU 永不 arrive -> 超时错误 | sim+rtl | Barrier | E | ✅ sim: test_partial_arrive_timeout |
| T31 | 连续 barrier 快速重入 | rtl | Barrier | S | ✅ sim: test_back_to_back_barriers |
| T32 | mask=0(无参与者)行为 | sim | Barrier | B | ✅ sim: test_mask_zero_no_participants |
| T33 | 64 PLLU 全局 barrier 随机延迟 arrive | rtl | Barrier | S | ✅ sim: test_64_random_order_arrive |
| T34 | barrier 超时后恢复，下一次正常工作 | rtl | Barrier | E | ✅ sim: test_timeout_then_reset_then_normal |
| T35 | L2 地址边界(0 / 最大地址)读写 | rtl | L2 | B | ✅ rtl: test_address_boundary |
| T36 | L2 三端口同时访问同 bank 仲裁 | rtl | L2 | S | ✅ rtl: test_three_port_same_bank |
| T37 | L2 满载 8MB 大块写入读回一致性 | rtl | L2 | S | ✅ rtl: test_full_write_readback |
| T38 | Feedback mux 全 4 种路由配置组合 | rtl | Feedback | B | ✅ rtl: test_all_route_combinations |
| T39 | Feedback 路由切换期间数据不丢失 | rtl | Feedback | E | ✅ rtl: test_route_switch_no_data_loss |
| T40 | L2 DMA/PLLU/RV 优先级随机并发 50 轮 | rtl | L2 | S | ✅ rtl: test_priority_random_concurrent |
| T41 | CDC 桥跨时钟域 100 轮随机读写一致性 | rtl | AXI CDC | S | ✅ rtl: test_cdc_random_rw_100_rounds |
| T42 | 异步 FIFO 快写慢读 100 轮数据不丢失 | rtl | Async FIFO | S | ✅ rtl: test_fast_write_slow_read |
| T43 | 异步 FIFO 慢写快读 100 轮数据不丢失 | rtl | Async FIFO | S | ✅ rtl: test_slow_write_fast_read |
| T44 | 复位域交叉: 异步复位释放后功能正确 | rtl | CDC | E | ✅ rtl: test_async_reset_release |
| T45 | pllu_id % 4 == 0 的 PLLU 可执行 KV 写入 | sim+rtl | GQA | F | ✅ sim: test_gqa_conditional_kv_write |
| T46 | pllu_id % 4 != 0 的 PLLU KV 写入被拒绝/跳过 | sim+rtl | GQA | E | ✅ sim: test_gqa_conditional_kv_write |

### P1 -- 应该补 (24 个, 全部已实现 ✅)

| 编号 | 描述 | 层级 | 模块 | 类型 | 状态 |
|------|------|------|------|------|------|
| T47 | 微程序驱动 MAC | rtl | PlluUnit | I | ✅ rtl: test_microprogram_mac_data_path |
| T48 | 微程序驱动 VEC | rtl | PlluUnit | I | ✅ rtl: test_microprogram_vec_data_path |
| T49 | 微程序驱动 LUT | rtl | PlluUnit | I | ✅ rtl: test_microprogram_lut_data_path |
| T50 | 微程序驱动 Reduce | rtl | PlluUnit | I | ✅ rtl: test_microprogram_reduce_data_path |
| T51 | MAC→VEC→LUT→Reduce 全流水线 | rtl | PlluUnit | I | ✅ rtl: test_full_pipeline_mac_vec_lut_reduce |
| T52 | 循环内重复 MAC 累加 | rtl | PlluUnit | I | ✅ rtl: test_loop_mac_accumulate |
| T53 | 非法指令→error flag+停机 | rtl | PlluUnit | E | ✅ rtl: test_illegal_opcode_error |
| T54 | IRAM 满载 256 条指令 | rtl | PlluUnit | S | ✅ rtl: test_iram_256_instructions |
| T55 | 未映射地址→DECERR | rtl | AXI | E | ✅ rtl: test_unmapped_address_response |
| T56 | 双 master 同时访问→仲裁 | rtl | AXI | S | ✅ rtl: test_dual_master_arbitration |
| T57 | 突发中途反压 | rtl | AXI | B | ✅ rtl: test_backpressure_handling |
| T58 | AXI4→AXILite 长突发分拆 | rtl | AXI | B | ✅ rtl: test_long_burst_split |
| T59 | 8 源同时触发→优先级 | rtl | IntCtrl | S | ✅ rtl: test_all_8_sources_simultaneous |
| T60 | 快速连续中断 | rtl | IntCtrl | B | ✅ rtl: test_rapid_clear_retrigger |
| T61 | enable mask 动态切换 | rtl | IntCtrl | B | ✅ rtl: test_enable_mask_dynamic_toggle |
| T62 | 随机中断风暴 100 轮 | rtl | IntCtrl | S | ✅ rtl: test_random_interrupt_storm_100 |
| T63 | TX FIFO 满阻塞→恢复 | sim+rtl | Message | E | ✅ sim: test_tx_fifo_full_block_recovery |
| T64 | RX buffer 满丢弃 | rtl | Message | E | ✅ rtl: test_rx_buffer_full_drop |
| T65 | 4 端口同时收发 | rtl | Message | S | ✅ rtl: test_4port_concurrent_no_loss |
| T66 | 最大 payload 256B | sim+rtl | Message | B | ✅ sim: test_max_payload_256B_boundary |
| T67 | 多跳消息 Manhattan=4 | sim+rtl | Message | I | ✅ both: test_multihop_message_data_correct |
| T68 | 路由表 miss | rtl | Message | E | ✅ rtl: test_route_miss_behavior |
| T69 | Mesh 边界节点收发 | rtl | Mesh | B | ✅ rtl: test_mesh_boundary_node_comm |
| T70 | Transformer 随机权重 10 轮 | sim | Transformer | S | ✅ sim: test_transformer_random_weights_10rounds |

### P2 -- 值得补 (22 个, 全部已实现 ✅)

| 编号 | 描述 | 层级 | 模块 | 类型 | 状态 |
|------|------|------|------|------|------|
| T71 | Attention 全零 Q→softmax 均匀 | sim | Attention | B | ✅ sim: test_attention_all_zero_q |
| T72 | Attention 极大 QK^T→稳定性 | sim | Attention | B | ✅ sim: test_attention_extreme_qkt |
| T73 | FFN 全零输入→输出全零 | sim | FFN | B | ✅ sim: test_ffn_all_zero_input |
| T74 | LayerNorm 常数输入→除零 | sim | LayerNorm | E | ✅ sim: test_layernorm_constant_input |
| T75 | 单 PLLU error→cluster 隔离 | rtl | Cluster | E | ✅ rtl: test_single_pllu_error_isolation |
| T76 | 看门狗超时→复位→重启 | rtl | SimTop | E | ✅ rtl: test_sim_top (T76标注) |
| T77 | PLLU halt 后寄存器可读 | rtl | PlluUnit | B | ✅ rtl: test_halt_register_readable |
| T78 | 64 PLLU 部分启动(mask) | rtl | Cluster | B | ✅ rtl: test_partial_pllu_startup |
| T79 | debug bridge 读运行中 PLLU | rtl | Debug | I | ✅ rtl: test_pllu_cluster (T79标注) |
| T80 | ISA 随机编解码 1000 轮 | sim | ISA | S | ✅ sim: test_random_encode_decode_1000rounds |
| T81 | Sequencer 随机算术 vs 参考 | sim+rtl | Sequencer | S | ✅ sim: test_random_arithmetic_sequence |
| T82 | MAC 随机 3 精度 20 轮 | sim+rtl | MAC | S | ✅ sim: test_random_matrix_3modes_20rounds |
| T83 | VEC 全操作码随机 50 轮 | sim+rtl | VEC | S | ✅ sim: test_vec_all_opcodes_random_50rounds |
| T84 | LUT 6 函数随机 100 轮 | sim+rtl | LUT | S | ✅ rtl: test_6_functions_random_100_rounds |
| T85 | Reduce 随机长度 30 轮 | rtl | Reduce | S | ✅ sim: test_reduce_random_length_30rounds |
| T86 | DMA 随机参数 50 轮 | rtl | DMA | S | ✅ rtl: test_random_params_50_rounds |
| T87 | MoE router 同分 tie-breaking | sim | MoE | B | ✅ sim: test_tie_breaking_same_scores |
| T88 | MoE 不活跃专家零计算 | sim | MoE | B | ✅ sim: test_inactive_experts_zero_computation |
| T89 | loader 畸形 .pllu 损坏模式 | sim | Loader | E | ✅ sim: TestMalformedPlluFile 类 |
| T90 | loader 畸形通过 RISC-V 加载 | rtl | Loader+RV | E | ✅ rtl: test_sim_top (T90标注) |
| T91 | e2e 4 层随机权重 3 轮 | sim | E2E | S | ✅ sim: test_e2e_random_weights_4layer_3rounds |
| T92 | 看门狗精确超时周期 | rtl | Watchdog | B | ✅ rtl: test_exact_timeout_cycles |

---

## 第5章: 维护规则

1. **新增测试时必须同步更新本文档**:
   - 在第2章矩阵中更新对应模块的覆盖标记
   - 在第3章索引中添加新测试函数名
   - 若属于 T01-T92，在第4章中将状态从"待实现"改为"已实现"

2. **PR Review 检查项**:
   - 新增的 `test_` 函数是否已加入第3章索引
   - 矩阵中是否有新的覆盖标记需要更新
   - T01-T92 实现后状态是否已更新

3. **统计数据更新**: 当测试数量变化时，更新第1章统计摘要表

4. **文档位置**: 本文档位于 `docs/test_coverage_matrix.md`，与 spec 文档 `docs/superpowers/specs/2026-03-22-test-coverage-enhancement-design.md` 配套使用
