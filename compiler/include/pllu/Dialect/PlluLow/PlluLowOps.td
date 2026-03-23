#ifndef PLLULOWOPS_TD
#define PLLULOWOPS_TD

include "PlluLowDialect.td"
include "mlir/IR/OpBase.td"
include "mlir/Interfaces/SideEffectInterfaces.td"

// 所有 PlluLow op 的基类
class PlluLow_Op<string mnemonic, list<Trait> traits = []> :
    Op<PlluLow_Dialect, mnemonic, traits>;

// ============================================================
// 数据移动 (8 ops)
// ============================================================

def PlluLow_NopOp : PlluLow_Op<"nop", [Pure]> {
  let summary = "空操作";
  let arguments = (ins);
  let results = (outs);
  let assemblyFormat = "attr-dict";
}

def PlluLow_LoadImmOp : PlluLow_Op<"load_imm"> {
  let summary = "加载14-bit立即数到寄存器: R[dst] = sext(imm)";
  let arguments = (ins I32Attr:$dst, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $imm attr-dict";
}

def PlluLow_LoadL1Op : PlluLow_Op<"load_l1"> {
  let summary = "从L1读16-bit word: R[dst] = L1[(R[src1]+imm)*2]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $imm attr-dict";
}

def PlluLow_StoreL1Op : PlluLow_Op<"store_l1"> {
  let summary = "写16-bit word到L1: L1[(R[src1]+imm)*2] = R[src2]";
  let arguments = (ins I32Attr:$src2, I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$src2 `,` $src1 `,` $imm attr-dict";
}

def PlluLow_LoadL1VOp : PlluLow_Op<"load_l1_v"> {
  let summary = "128-bit向量加载: VEC[dst] = L1[R[src1]*16]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 attr-dict";
}

def PlluLow_MoveOp : PlluLow_Op<"move"> {
  let summary = "寄存器间移动: R[dst] = R[src1]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 attr-dict";
}

def PlluLow_L2LoadVOp : PlluLow_Op<"l2_load_v"> {
  let summary = "L2到L1向量加载: L1[R[dst]*16] <- L2[(R[src1]+sext(imm))*16]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $imm attr-dict";
}

def PlluLow_L2StoreVOp : PlluLow_Op<"l2_store_v"> {
  let summary = "L1到L2向量存储: L2[(R[src1]+sext(imm))*16] <- L1[R[src2]*16]";
  let arguments = (ins I32Attr:$src2, I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$src2 `,` $src1 `,` $imm attr-dict";
}

// ============================================================
// 计算触发 (8 ops)
// ============================================================

def PlluLow_MacStartOp : PlluLow_Op<"mac_start"> {
  let summary = "MAC脉动阵列启动: src1=权重基址, src2=激活基址, k=imm[13:0]";
  let arguments = (ins I32Attr:$src1, I32Attr:$src2, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$src1 `,` $src2 `,` $imm attr-dict";
}

def PlluLow_MacConfigOp : PlluLow_Op<"mac_config"> {
  let summary = "MAC配置: imm[1:0]=prec(0=W4A4,1=W4A8,2=FP16) [2]=accum [4]=dequant";
  let arguments = (ins I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$imm attr-dict";
}

def PlluLow_VecOpOp : PlluLow_Op<"vec_op"> {
  let summary = "向量ALU操作: imm[3:0]=op_code, imm[12:4]=lane_mask(9-bit)";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$src2, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $src2 `,` $imm attr-dict";
}

def PlluLow_LutExecOp : PlluLow_Op<"lut_exec"> {
  let summary = "LUT查表执行, 3周期延迟: R[dst] = LUT[R[src1]+imm]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $imm attr-dict";
}

def PlluLow_ReduceOpOp : PlluLow_Op<"reduce_op"> {
  let summary = "归约操作: imm[2:0]=op(sum/max/argmax/prefix_scan), imm[6:3]=length(1-8)";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $imm attr-dict";
}

def PlluLow_PqPushOp : PlluLow_Op<"pq_push"> {
  let summary = "优先队列入队: PQ.push(R[src1])";
  let arguments = (ins I32Attr:$src1);
  let results = (outs);
  let assemblyFormat = "$src1 attr-dict";
}

def PlluLow_PqPopOp : PlluLow_Op<"pq_pop"> {
  let summary = "优先队列出队: R[dst] = PQ.pop()";
  let arguments = (ins I32Attr:$dst);
  let results = (outs);
  let assemblyFormat = "$dst attr-dict";
}

def PlluLow_PqResetOp : PlluLow_Op<"pq_reset"> {
  let summary = "PQ重置: k = imm[2:0]+1 (k=1..8)";
  let arguments = (ins I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$imm attr-dict";
}

// ============================================================
// 配置 (5 ops)
// ============================================================

def PlluLow_SetRouteOp : PlluLow_Op<"set_route"> {
  let summary = "反馈总线路由配置: route_cfg = R[src1]";
  let arguments = (ins I32Attr:$src1);
  let results = (outs);
  let assemblyFormat = "$src1 attr-dict";
}

def PlluLow_SetLutOp : PlluLow_Op<"set_lut"> {
  let summary = "LUT表加载(含range_min/range_max/table): src1=L1基址, imm=条目数";
  let arguments = (ins I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$src1 `,` $imm attr-dict";
}

def PlluLow_SetPrecOp : PlluLow_Op<"set_prec"> {
  let summary = "全局精度配置: imm[1:0]=prec";
  let arguments = (ins I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$imm attr-dict";
}

def PlluLow_ConfigMsgOp : PlluLow_Op<"config_msg"> {
  let summary = "消息路由表配置: entry[imm] = R[src1]";
  let arguments = (ins I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$src1 `,` $imm attr-dict";
}

def PlluLow_MacSetScaleOp : PlluLow_Op<"mac_set_scale"> {
  let summary = "加载8×FP16 dequant scale: scale[0..7] = L1[R[src1]..R[src1]+7]";
  let arguments = (ins I32Attr:$src1);
  let results = (outs);
  let assemblyFormat = "$src1 attr-dict";
}

// ============================================================
// DMA (4 ops)
// ============================================================

def PlluLow_DmaReqOp : PlluLow_Op<"dma_req"> {
  let summary = "DMA请求: imm[9:0]=len, imm[11:10]=base_sel, imm[13:12]=dir(0=L2->L1,1=L1->L2)";
  let arguments = (ins I32Attr:$src1, I32Attr:$src2, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$src1 `,` $src2 `,` $imm attr-dict";
}

def PlluLow_DmaReq2dOp : PlluLow_Op<"dma_req_2d"> {
  let summary = "2D DMA传输: dst=行步长寄存器, src1=L1地址, src2=L2地址, imm=行数/列数";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$src2, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $src2 `,` $imm attr-dict";
}

def PlluLow_SwapBufferOp : PlluLow_Op<"swap_buffer"> {
  let summary = "L1双缓冲切换: active_buf ^= 1";
  let arguments = (ins);
  let results = (outs);
  let assemblyFormat = "attr-dict";
}

def PlluLow_DmaWaitOp : PlluLow_Op<"dma_wait"> {
  let summary = "等待当前DMA传输完成";
  let arguments = (ins);
  let results = (outs);
  let assemblyFormat = "attr-dict";
}

// ============================================================
// 同步 (4 ops)
// ============================================================

def PlluLow_WaitDoneOp : PlluLow_Op<"wait_done"> {
  let summary = "等待计算单元完成: imm[3:0]=unit_mask(MAC/VEC/LUT/REDUCE)";
  let arguments = (ins I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$imm attr-dict";
}

def PlluLow_WaitMsgOp : PlluLow_Op<"wait_msg"> {
  let summary = "等待消息到达: imm[2:0]=match_type";
  let arguments = (ins I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$imm attr-dict";
}

def PlluLow_BarrierOp : PlluLow_Op<"barrier"> {
  let summary = "全局Barrier同步: imm=peer_mask(0=广播到全部64 PLLU)";
  let arguments = (ins I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$imm attr-dict";
}

def PlluLow_SendMsgOp : PlluLow_Op<"send_msg"> {
  let summary = "发送消息: src1=目标PLLU_ID, src2=消息载荷, imm=消息类型";
  let arguments = (ins I32Attr:$src1, I32Attr:$src2, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$src1 `,` $src2 `,` $imm attr-dict";
}

// ============================================================
// 控制流 (5 ops)
// ============================================================

def PlluLow_LoopStartOp : PlluLow_Op<"loop_start"> {
  let summary = "循环开始: 压栈(imm次), 最多3级嵌套, 使用R13-R15作计数器";
  let arguments = (ins I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$imm attr-dict";
}

def PlluLow_LoopEndOp : PlluLow_Op<"loop_end"> {
  let summary = "循环结束: 弹栈并判断是否跳回loop_start";
  let arguments = (ins);
  let results = (outs);
  let assemblyFormat = "attr-dict";
}

def PlluLow_BranchIfOp : PlluLow_Op<"branch_if"> {
  let summary = "条件跳转: if R[src1] != 0 then PC += sext(imm)";
  let arguments = (ins I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$src1 `,` $imm attr-dict";
}

def PlluLow_BranchOp : PlluLow_Op<"branch"> {
  let summary = "无条件跳转: PC += sext(imm)";
  let arguments = (ins I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$imm attr-dict";
}

def PlluLow_HaltOp : PlluLow_Op<"halt"> {
  let summary = "停机: 通知RISC-V本PLLU执行完毕";
  let arguments = (ins);
  let results = (outs);
  let assemblyFormat = "attr-dict";
}

// ============================================================
// 寄存器算术 (8 ops)
// ============================================================

def PlluLow_AddROp : PlluLow_Op<"add_r"> {
  let summary = "整数加法: R[dst] = R[src1] + R[src2]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$src2);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $src2 attr-dict";
}

def PlluLow_SubROp : PlluLow_Op<"sub_r"> {
  let summary = "整数减法: R[dst] = R[src1] - R[src2]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$src2);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $src2 attr-dict";
}

def PlluLow_MulROp : PlluLow_Op<"mul_r"> {
  let summary = "整数乘法(低16位): R[dst] = R[src1] * R[src2]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$src2);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $src2 attr-dict";
}

def PlluLow_ShlROp : PlluLow_Op<"shl_r"> {
  let summary = "逻辑左移: R[dst] = R[src1] << imm[3:0]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $imm attr-dict";
}

def PlluLow_ShrROp : PlluLow_Op<"shr_r"> {
  let summary = "逻辑右移(非算术): R[dst] = R[src1] >> imm[3:0]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $imm attr-dict";
}

def PlluLow_AndROp : PlluLow_Op<"and_r"> {
  let summary = "按位与: R[dst] = R[src1] & R[src2]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$src2);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $src2 attr-dict";
}

def PlluLow_OrROp : PlluLow_Op<"or_r"> {
  let summary = "按位或: R[dst] = R[src1] | R[src2]";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$src2);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $src2 attr-dict";
}

def PlluLow_CmpROp : PlluLow_Op<"cmp_r"> {
  let summary = "比较操作: imm[1:0]=mode(0=eq,1=lt,2=max,3=min), R[dst]=结果";
  let arguments = (ins I32Attr:$dst, I32Attr:$src1, I32Attr:$src2, I32Attr:$imm);
  let results = (outs);
  let assemblyFormat = "$dst `,` $src1 `,` $src2 `,` $imm attr-dict";
}

#endif // PLLULOWOPS_TD
