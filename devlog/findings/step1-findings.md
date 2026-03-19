# Step 1 发现

## P2: hardware_spec.md 指令计数错误

spec §3.2 末尾写"指令总数: 35条"，但逐条数编码表实际是 **40条**。

分组统计: 数据移动6 + 计算触发8 + 配置5 + DMA4 + 同步4 + 控制流5 + 寄存器算术8 = 40

dev_guide.md §4 验收标准也引用了"35条"，同样需要更正。

## P3: DMA_REQ_2D 的 dst 字段实际用作源寄存器

spec 中 DMA_REQ_2D 语法写 `src1,src2,imm` 但语义描述说"行宽和步长从R[dst]读取"。
dst 字段虽然叫"目标寄存器"，在此指令中实际是读取用途。INST_META 已设为 `("dst", "src1", "src2", "imm")` 以确保可汇编。

## P3: LOAD_IMM 立即数也是有符号的

spec 明确写 `R[dst] = sign_extend(imm[13:0])`，反汇编器需要对 LOAD_IMM 做符号扩展显示，否则 `LOAD_IMM R1, -1` 反汇编会变成 `LOAD_IMM R1, 16383` 导致往返不一致。已在 INST_META 中通过 `signed_imm=True` 标记。
