#ifndef PLLULOWDIALECT_TD
#define PLLULOWDIALECT_TD

include "mlir/IR/OpBase.td"

def PlluLow_Dialect : Dialect {
  let name = "pllu_low";
  let summary = "PLLU-T1 ISA指令级Dialect (42 ops)";
  let description = [{
    PlluLow Dialect 是 PLLU-T1 编译器的指令级 IR。
    42 个 op 与 ISA 42 条指令 1:1 对应，操作数精确映射硬件编码字段。
  }];
  let cppNamespace = "::pllu::pllu_low";
}

#endif // PLLULOWDIALECT_TD
