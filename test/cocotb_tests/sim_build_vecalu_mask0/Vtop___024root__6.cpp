// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Design implementation internals
// See Vtop.h for the primary calling header

#include "Vtop__pch.h"

void Vtop___024root___nba_sequent__TOP__3(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___nba_sequent__TOP__3\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_5 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_26));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_26 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_26));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_26 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_26));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_27 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_27) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_27_6)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_59 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_10)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_10)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_10)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_50)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_10)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_50
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_10)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_55
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_10)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_10)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_55
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_10)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_50
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_10)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_10)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_43) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_10)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_43) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_43) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_59) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_60))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_61 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_11));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_11 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_11));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_11 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_11));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_6 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_28));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_28 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_28));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_28 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_28));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_29 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_29) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_29_6)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_66 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_12)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_12)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_12)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_60)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_12)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_60
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_12)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_66
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_12)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_12)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_66
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_12)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_60
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_12)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_12)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_51) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_12)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_51) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_51) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_66) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_67))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_68 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_13));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_13 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_13));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_13 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_13));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_7 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_30));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_30 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_30));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_30 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_30));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_31 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_31) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_31_6)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_73 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_14)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_14)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_14)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_70)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_14)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_70
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_14)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_77
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_14)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_14)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_77
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_14)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_70
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_14)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_14)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_59) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_14)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_59) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_59) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_73) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_74))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_75 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_15));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_15 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_15));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_15 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_15));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_1 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_18));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_18 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_18));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_18 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_18));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_19 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_19) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_19_6)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_31 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_2)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_2)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_2)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_10)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_2)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_10
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_2)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_11
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_2)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_2)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_11
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_2)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_10
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_2)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_2)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_11) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_2)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_11) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_11) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_31) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_32))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_33 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_3));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_3 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_3));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_3 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_3));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_0 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_16));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_16 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_16));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_16 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_16));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_17 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_17) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l395_17_6)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_24 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_3) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_3) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_3) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_24) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_25))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_26 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_1));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_1 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_1));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_1 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_1));
    vlSelfRef.VecAlu__DOT___zz_fp32_add_r_2 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_20)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_20)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_20)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_2)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_20)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_2
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_20)
                                                      ? vlSelfRef.VecAlu__DOT__b_fp32_2
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_20)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_20)
                                                        ? vlSelfRef.VecAlu__DOT__b_fp32_2
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_20)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_2
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_20)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_20)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_83) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_20)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_83) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_83) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_2) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_add_r_2_1))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_2 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_21));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_21 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_21));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_21 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_21));
    vlSelfRef.VecAlu__DOT___zz_add_result_2_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_38 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_14 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_38)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_38))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_14 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_38)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_14 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_38));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_14 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_38 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_28 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_38);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_40 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_5)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_5)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_5)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_25)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_5)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_25
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_5)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_32
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_5)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_5)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_32
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_5)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_25
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_5)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_5)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_23) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_5)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_23) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_23) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_40) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_41))))))))))));
    vlSelfRef.VecAlu__DOT___zz_fp32_add_r_3 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_22)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_22)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_22)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_3)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_22)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_3
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_22)
                                                      ? vlSelfRef.VecAlu__DOT__b_fp32_3
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_22)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_22)
                                                        ? vlSelfRef.VecAlu__DOT__b_fp32_3
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_22)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_3
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_22)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_22)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_91) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_22)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_91) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_91) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_3) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_add_r_3_1))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_3 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_23));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_23 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_23));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_23 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_23));
    vlSelfRef.VecAlu__DOT___zz_add_result_3_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_45 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_17 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_45)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_45))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_17 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_45)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_17 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_45));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_17 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_45 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_34 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_45);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_47 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_7)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_7)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_7)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_35)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_7)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_35
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_7)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_43
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_7)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_7)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_43
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_7)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_35
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_7)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_7)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_31) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_7)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_31) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_31) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_47) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_48))))))))))));
    vlSelfRef.VecAlu__DOT___zz_fp32_add_r_4 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_24)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_24)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_24)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_4)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_24)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_4
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_24)
                                                      ? vlSelfRef.VecAlu__DOT__b_fp32_4
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_24)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_24)
                                                        ? vlSelfRef.VecAlu__DOT__b_fp32_4
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_24)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_4
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_24)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_24)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_99) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_24)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_99) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_99) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_4) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_add_r_4_1))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_4 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_25));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_25 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_25));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_25 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_25));
    vlSelfRef.VecAlu__DOT___zz_add_result_4_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_52 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_20 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_52)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_52))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_20 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_52)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_20 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_52));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_20 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_52 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_40 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_52);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_54 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_9)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_9)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_9)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_45)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_9)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_45
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_9)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_54
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_9)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_9)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_54
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_9)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_45
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_9)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_9)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_39) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_9)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_39) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_39) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_54) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_55))))))))))));
    vlSelfRef.VecAlu__DOT___zz_fp32_add_r_5 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_26)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_26)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_26)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_5)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_26)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_5
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_26)
                                                      ? vlSelfRef.VecAlu__DOT__b_fp32_5
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_26)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_26)
                                                        ? vlSelfRef.VecAlu__DOT__b_fp32_5
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_26)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_5
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_26)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_26)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_107) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_26)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_107) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_107) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_5) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_add_r_5_1))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_5 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_27));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_27 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_27));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_27 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_27));
    vlSelfRef.VecAlu__DOT___zz_add_result_5_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_59 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_23 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_59)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_59))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_23 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_59)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_23 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_59));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_23 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_59 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_46 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_59);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_61 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_11)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_11)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_11)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_55)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_11)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_55
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_11)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_65
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_11)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_11)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_65
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_11)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_55
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_11)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_11)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_47) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_11)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_47) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_47) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_61) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_62))))))))))));
    vlSelfRef.VecAlu__DOT___zz_fp32_add_r_6 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_28)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_28)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_28)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_6)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_28)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_6
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_28)
                                                      ? vlSelfRef.VecAlu__DOT__b_fp32_6
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_28)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_28)
                                                        ? vlSelfRef.VecAlu__DOT__b_fp32_6
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_28)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_6
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_28)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_28)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_115) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_28)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_115) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_115) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_6) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_add_r_6_1))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_6 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_29));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_29 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_29));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_29 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_29));
    vlSelfRef.VecAlu__DOT___zz_add_result_6_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_66 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_26 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_66)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_66))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_26 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_66)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_26 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_66));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_26 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_66 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_52 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_66);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_68 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_13)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_13)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_13)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_65)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_13)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_65
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_13)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_76
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_13)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_13)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_76
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_13)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_65
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_13)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_13)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_55) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_13)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_55) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_55) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_68) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_69))))))))))));
    vlSelfRef.VecAlu__DOT___zz_fp32_add_r_7 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_30)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_30)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_30)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_7)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_30)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_7
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_30)
                                                      ? vlSelfRef.VecAlu__DOT__b_fp32_7
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_30)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_30)
                                                        ? vlSelfRef.VecAlu__DOT__b_fp32_7
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_30)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_7
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_30)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_30)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_123) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_30)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_123) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_123) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_7) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_add_r_7_1))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_7 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_31));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_31 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_31));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_31 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_31));
    vlSelfRef.VecAlu__DOT___zz_add_result_7_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_73 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_29 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_73)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_73))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_29 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_73)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_29 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_73));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_29 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_73 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_58 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_73);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_75 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_15)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_15)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_15)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_75)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_15)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_75
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_15)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_87
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_15)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_15)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_87
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_15)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_75
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_15)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_15)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_63) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_15)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_63) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_63) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_75) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_76))))))))))));
    vlSelfRef.VecAlu__DOT___zz_fp32_add_r_1 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_18)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_18)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_18)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_1)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_18)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_1
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_18)
                                                      ? vlSelfRef.VecAlu__DOT__b_fp32_1
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_18)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_18)
                                                        ? vlSelfRef.VecAlu__DOT__b_fp32_1
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_18)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_1
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_18)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_18)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_75) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_18)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_75) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_75) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_1) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_add_r_1_1))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_1 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_19));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_19 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_19));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_19 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_19));
    vlSelfRef.VecAlu__DOT___zz_add_result_1_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_31 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_11 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_31)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_31))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_11 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_31)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_11 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_31));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_11 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_31 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_22 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_31);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_33 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_3)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_3)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_3)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_15)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_3)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_15
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_3)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_21
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_3)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_3)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_21
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_3)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_15
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_3)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_3)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_15) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_3)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_15) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_15) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_33) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_34))))))))))));
    vlSelfRef.VecAlu__DOT___zz_fp32_add_r_0 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_16)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_16)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_16)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_0)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_16)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_0
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_16)
                                                      ? vlSelfRef.VecAlu__DOT__b_fp32_0
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_16)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_16)
                                                        ? vlSelfRef.VecAlu__DOT__b_fp32_0
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_16)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_0
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_16)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_16)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_67) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_16)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_67) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_67) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_add_r_0) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_add_r_0_1))))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_0 
        = (0x000000ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_17));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_17 = VL_LTES_III(10, 0x00ffU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_17));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_17 = VL_GTES_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l395_17));
    vlSelfRef.VecAlu__DOT___zz_add_result_0_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_24 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_8 = (IData)(
                                                         ((0x7f800000U 
                                                           == 
                                                           (0x7f800000U 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_24)) 
                                                          & (0U 
                                                             != 
                                                             (0x007fffffU 
                                                              & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_24))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_8 = (IData)(
                                                         (0x7f800000U 
                                                          == 
                                                          (0x7fffffffU 
                                                           & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_24)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_8 = (0U 
                                                  == 
                                                  (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_24));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_8 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_24 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_16 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_24);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_26 
        = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_1)
            ? 0x7fc00000U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_1)
                              ? ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_1)
                                  ? 0x7fc00000U : vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_5)
                              : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_1)
                                  ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_5
                                  : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_1)
                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_10
                                      : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_1)
                                          ? 0U : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_1)
                                                   ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_10
                                                   : 
                                                  ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_1)
                                                    ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l295_5
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_1)
                                                     ? 0U
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_1)
                                                      ? 
                                                     (0x7f800000U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_7) 
                                                         << 0x0000001fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_1)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_7) 
                                                       << 0x0000001fU)
                                                       : 
                                                      (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_7) 
                                                        << 0x0000001fU) 
                                                       | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l421_26) 
                                                           << 0x00000017U) 
                                                          | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_27))))))))))));
    vlSelfRef.VecAlu__DOT__fp32_add_r_2 = vlSelfRef.VecAlu__DOT___zz_fp32_add_r_2;
    vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_2 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_21)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_21)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_21)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_2)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_21)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_2
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_21)
                                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_90
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_21)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_21)
                                                        ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_90
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_21)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_2
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_21)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_21)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_87) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_21)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_87) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_87) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_2) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_2_1))))))))))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_14 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_14));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_14_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_14;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_14 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_14)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_42 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_28);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_29_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_28 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_29_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_28 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT___zz_sub_result_2_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_40 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_15 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_40)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_40))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_15 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_40)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_15 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_40));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_15 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_40 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_30 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_40);
    vlSelfRef.VecAlu__DOT__fp32_add_r_3 = vlSelfRef.VecAlu__DOT___zz_fp32_add_r_3;
    vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_3 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_23)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_23)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_23)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_3)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_23)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_3
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_23)
                                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_91
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_23)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_23)
                                                        ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_91
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_23)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_3
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_23)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_23)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_95) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_23)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_95) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_95) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_3) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_3_1))))))))))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_17 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_17));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_17_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_17;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_17 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_17)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_51 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_34);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_35_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_34 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_35_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_34 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT___zz_sub_result_3_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_47 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_18 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_47)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_47))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_18 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_47)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_18 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_47));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_18 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_47 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_36 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_47);
    vlSelfRef.VecAlu__DOT__fp32_add_r_4 = vlSelfRef.VecAlu__DOT___zz_fp32_add_r_4;
    vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_4 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_25)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_25)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_25)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_4)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_25)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_4
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_25)
                                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_92
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_25)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_25)
                                                        ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_92
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_25)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_4
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_25)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_25)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_103) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_25)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_103) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_103) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_4) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_4_1))))))))))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_20 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_20));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_20_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_20;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_20 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_20)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_60 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_40);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_41_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_40 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_41_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_40 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT___zz_sub_result_4_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_54 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_21 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_54)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_54))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_21 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_54)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_21 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_54));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_21 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_54 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_42 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_54);
    vlSelfRef.VecAlu__DOT__fp32_add_r_5 = vlSelfRef.VecAlu__DOT___zz_fp32_add_r_5;
    vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_5 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_27)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_27)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_27)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_5)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_27)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_5
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_27)
                                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_93
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_27)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_27)
                                                        ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_93
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_27)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_5
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_27)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_27)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_111) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_27)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_111) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_111) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_5) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_5_1))))))))))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_23 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_23));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_23_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_23;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_23 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_23)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_69 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_46);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_47_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_46 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_47_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_46 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT___zz_sub_result_5_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_61 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_24 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_61)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_61))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_24 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_61)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_24 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_61));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_24 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_61 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_48 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_61);
    vlSelfRef.VecAlu__DOT__fp32_add_r_6 = vlSelfRef.VecAlu__DOT___zz_fp32_add_r_6;
    vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_6 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_29)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_29)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_29)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_6)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_29)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_6
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_29)
                                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_94
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_29)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_29)
                                                        ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_94
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_29)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_6
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_29)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_29)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_119) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_29)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_119) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_119) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_6) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_6_1))))))))))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_26 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_26));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_26_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_26;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_26 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_26)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_78 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_52);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_53_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_52 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_53_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_52 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT___zz_sub_result_6_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_68 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_27 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_68)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_68))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_27 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_68)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_27 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_68));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_27 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_68 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_54 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_68);
    vlSelfRef.VecAlu__DOT__fp32_add_r_7 = vlSelfRef.VecAlu__DOT___zz_fp32_add_r_7;
    vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_7 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_31)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_31)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_31)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_7)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_31)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_7
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_31)
                                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_95
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_31)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_31)
                                                        ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_95
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_31)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_7
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_31)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_31)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_127) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_31)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_127) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_127) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_7) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_7_1))))))))))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_29 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_29));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_29_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_29;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_29 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_29)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_87 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_58);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_59_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_58 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_59_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_58 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT___zz_sub_result_7_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_75 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_30 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_75)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_75))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_30 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_75)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_30 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_75));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_30 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_75 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_60 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_75);
    vlSelfRef.VecAlu__DOT__fp32_add_r_1 = vlSelfRef.VecAlu__DOT___zz_fp32_add_r_1;
    vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_1 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_19)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_19)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_19)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_1)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_19)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_1
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_19)
                                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_89
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_19)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_19)
                                                        ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_89
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_19)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_1
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_19)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_19)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_79) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_19)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_79) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_79) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_1) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_1_1))))))))))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_11 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_11));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_11_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_11;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_11 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_11)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_33 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_22);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_23_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_22 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_23_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_22 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT___zz_sub_result_1_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_33 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_12 = (IData)(
                                                          ((0x7f800000U 
                                                            == 
                                                            (0x7f800000U 
                                                             & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_33)) 
                                                           & (0U 
                                                              != 
                                                              (0x007fffffU 
                                                               & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_33))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_12 = (IData)(
                                                          (0x7f800000U 
                                                           == 
                                                           (0x7fffffffU 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_33)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_12 = (0U 
                                                   == 
                                                   (0x7fffffffU 
                                                    & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_33));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_12 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_33 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_24 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_33);
    vlSelfRef.VecAlu__DOT__fp32_add_r_0 = vlSelfRef.VecAlu__DOT___zz_fp32_add_r_0;
    vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_0 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l280_17)
                                                ? 0x7fc00000U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l283_17)
                                                    ? 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l284_17)
                                                     ? 0x7fc00000U
                                                     : vlSelfRef.VecAlu__DOT__a_fp32_0)
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l289_17)
                                                     ? vlSelfRef.VecAlu__DOT__a_fp32_0
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l291_17)
                                                      ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_88
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l293_17)
                                                       ? 0U
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l295_17)
                                                        ? vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l297_88
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l297_17)
                                                         ? vlSelfRef.VecAlu__DOT__a_fp32_0
                                                         : 
                                                        ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l342_17)
                                                          ? 0U
                                                          : 
                                                         ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l395_17)
                                                           ? 
                                                          (0x7f800000U 
                                                           | ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_71) 
                                                              << 0x0000001fU))
                                                           : 
                                                          ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l397_17)
                                                            ? 
                                                           ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_71) 
                                                            << 0x0000001fU)
                                                            : 
                                                           (((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l334_71) 
                                                             << 0x0000001fU) 
                                                            | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_fp32_sub_r_0) 
                                                                << 0x00000017U) 
                                                               | vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_0_1))))))))))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_8 = (0x67U 
                                                  > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_8));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_8_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_8;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_8 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_8)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_24 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_16);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_17_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_16 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_17_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_16 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT___zz_sub_result_0_1 = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_26 
                                                 >> 0x0000001fU);
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_9 = (IData)(
                                                         ((0x7f800000U 
                                                           == 
                                                           (0x7f800000U 
                                                            & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_26)) 
                                                          & (0U 
                                                             != 
                                                             (0x007fffffU 
                                                              & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_26))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_9 = (IData)(
                                                         (0x7f800000U 
                                                          == 
                                                          (0x7fffffffU 
                                                           & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_26)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_9 = (0U 
                                                  == 
                                                  (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_26));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_9 
        = (0x000000ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_26 
                          >> 0x00000017U));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_18 
        = (0x007fffffU & vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l421_26);
    vlSelfRef.VecAlu__DOT__fp32_sub_r_2 = vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_2;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_14 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_14_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_14 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_14));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_29 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_29_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_29_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_29_3;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_15 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_15));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_15_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_15;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_15 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_15)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_45 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_30);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_31_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_30 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_31_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_30 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT__fp32_sub_r_3 = vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_3;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_17 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_17_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_17 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_17));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_35 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_35_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_35_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_35_3;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_18 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_18));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_18_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_18;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_18 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_18)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_54 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_36);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_37_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_36 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_37_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_36 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT__fp32_sub_r_4 = vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_20 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_20_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_20 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_20));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_41 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_41_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_41_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_41_3;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_21 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_21));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_21_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_21;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_21 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_21)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_63 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_42);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_43_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_42 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_43_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_42 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT__fp32_sub_r_5 = vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_5;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_23 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_23_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_23 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_23));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_47 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_47_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_47_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_47_3;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_24 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_24));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_24_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_24;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_24 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_24)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_72 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_48);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_49_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_48 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_49_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_48 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT__fp32_sub_r_6 = vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_6;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_26 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_26_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_26 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_26));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_53 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_53_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_53_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_53_3;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_27 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_27));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_27_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_27;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_27 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_27)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_81 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_54);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_55_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_54 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_55_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_54 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT__fp32_sub_r_7 = vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_7;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_29 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_29_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_29 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_29));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_59 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_59_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_59_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_59_3;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_30 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_30));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_30_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_30;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_30 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_30)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_90 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_60);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_61_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_60 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_61_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_60 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT__fp32_sub_r_1 = vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_11 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_11_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_11 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_11));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_23 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_23_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_23_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_23_3;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_12 = (0x67U 
                                                   > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_12));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_12_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_12;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_12 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_12)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_36 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_24);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_25_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_24 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_25_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_24 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT__fp32_sub_r_0 = vlSelfRef.VecAlu__DOT___zz_fp32_sub_r_0;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_8 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_8_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_8 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_8));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_17 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_17_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_17_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_17_3;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_9 = (0x67U 
                                                  > (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_9));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_9_1 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_9;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_9 
        = (0x000000ffU & ((IData)(0x7eU) - (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l450_9)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_27 
        = (0x00800000U | vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_18);
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_19_1 
        = (0x000003ffU & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_18 
                          >> 0x0000000dU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_19_3 
        = (1U & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_18 
                 >> 0x0000000cU));
    vlSelfRef.VecAlu__DOT__s0_fp32_result_2 = 0U;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_14 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_14) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_42 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_14));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_14 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_14));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_43 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_14) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_29 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_29) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_29_2)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_15 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_15_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_15 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_15));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_31 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_31_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_31_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_31_3;
    vlSelfRef.VecAlu__DOT__s0_fp32_result_3 = 0U;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_17 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_17) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_51 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_17));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_17 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_17));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_52 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_17) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_35 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_35) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_35_2)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_18 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_18_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_18 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_18));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_37 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_37_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_37_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_37_3;
    vlSelfRef.VecAlu__DOT__s0_fp32_result_4 = 0U;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_20 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_20) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_60 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_20));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_20 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_20));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_61 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_20) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_41 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_41) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_41_2)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_21 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_21_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_21 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_21));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_43 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_43_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_43_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_43_3;
    vlSelfRef.VecAlu__DOT__s0_fp32_result_5 = 0U;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_23 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_23) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_69 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_23));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_23 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_23));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_70 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_23) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_47 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_47) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_47_2)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_24 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_24_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_24 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_24));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_49 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_49_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_49_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_49_3;
    vlSelfRef.VecAlu__DOT__s0_fp32_result_6 = 0U;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_26 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_26) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_78 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_26));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_26 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_26));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_79 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_26) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_53 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_53) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_53_2)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_27 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_27_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_27 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_27));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_55 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_55_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_55_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_55_3;
    vlSelfRef.VecAlu__DOT__s0_fp32_result_7 = 0U;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_29 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_29) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_87 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_29));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_29 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_29));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_88 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_29) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_59 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_59) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_59_2)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_30 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_30_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_30 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_30));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_61 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_61_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_61_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_61_3;
    vlSelfRef.VecAlu__DOT__s0_fp32_result_1 = 0U;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_11 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_11) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_33 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_11));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_11 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_11));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_34 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_11) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_23 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_23) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_23_2)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_12 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_12_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_12 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_12));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_25 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_25_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_25_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_25_3;
    vlSelfRef.VecAlu__DOT__s0_fp32_result_0 = 0U;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_8 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_8) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_24 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_8));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_8 = (0U 
                                                  == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_8));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_25 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_8) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_17 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_17) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_17_2)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_9 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_9_1;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_9 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l457_9));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_19 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_19_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_19_2 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_19_3;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_14 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_14));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_14 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_14));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_43 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_14)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_43)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_42 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_43))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_14 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_29) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_15 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_15) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_45 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_15));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_15 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_15));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_46 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_15) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_31 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_31) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_31_2)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_17 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_17));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_17 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_17));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_52 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_17)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_52)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_51 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_52))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_17 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_35) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_18 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_18) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_54 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_18));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_18 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_18));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_55 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_18) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_37 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_37) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_37_2)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_20 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_20));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_20 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_20));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_61 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_20)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_61)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_60 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_61))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_20 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_41) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_21 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_21) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_63 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_21));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_21 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_21));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_64 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_21) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_43 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_43) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_43_2)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_23 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_23));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_23 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_23));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_70 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_23)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_70)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_69 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_70))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_23 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_47) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_24 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_24) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_72 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_24));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_24 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_24));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_73 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_24) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_49 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_49) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_49_2)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_26 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_26));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_26 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_26));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_79 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_26)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_79)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_78 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_79))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_26 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_53) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_27 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_27) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_81 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_27));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_27 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_27));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_82 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_27) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_55 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_55) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_55_2)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_29 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_29));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_29 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_29));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_88 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_29)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_88)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_87 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_88))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_29 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_59) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_30 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_30) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_90 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_30));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_30 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_30));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_91 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_30) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_61 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_61) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_61_2)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_11 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_11));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_11 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_11));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_34 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_11)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_34)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_33 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_34))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_11 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_23) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_12 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_12) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_36 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_12));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_12 = (0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_12));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_37 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_12) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_25 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_25) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_25_2)));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_8 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_8));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_8 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_8));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_25 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_8)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_25)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_24 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_25))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_8 = (1U 
                                                  & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_17) 
                                                     >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_9 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l431_9) 
                          - (IData)(0x0070U)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29_2 
        = (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_27 
           >> (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_9));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_9 = (0U 
                                                  == (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_9));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_28 
        = (0x0000001fU & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l457_9) 
                          - (IData)(1U)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_19 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_19) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l440_19_2)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_43;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_14) {
        vlSelfRef.VecAlu__DOT___zz_add_result_2_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_14_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_add_result_2_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_29));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_14_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_15 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_15));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_15 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_15));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_46 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_15)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_46)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_45 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_46))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_15 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_31) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_52;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_17) {
        vlSelfRef.VecAlu__DOT___zz_add_result_3_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_17_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_add_result_3_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_35));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_17_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_18 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_18));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_18 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_18));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_55 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_18)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_55)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_54 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_55))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_18 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_37) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_61;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_20) {
        vlSelfRef.VecAlu__DOT___zz_add_result_4_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_20_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_add_result_4_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_41));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_20_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_21 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_21));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_21 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_21));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_64 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_21)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_64)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_63 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_64))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_21 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_43) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_70;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_23) {
        vlSelfRef.VecAlu__DOT___zz_add_result_5_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_23_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_add_result_5_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_47));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_23_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_24 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_24));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_24 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_24));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_73 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_24)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_73)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_72 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_73))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_24 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_49) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_79;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_26) {
        vlSelfRef.VecAlu__DOT___zz_add_result_6_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_26_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_add_result_6_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_53));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_26_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_27 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_27));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_27 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_27));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_82 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_27)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_82)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_81 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_82))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_27 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_55) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_88;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_29) {
        vlSelfRef.VecAlu__DOT___zz_add_result_7_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_29_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_add_result_7_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_59));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_29_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_30 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_30));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_30 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_30));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_91 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_30)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_91)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_90 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_91))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_30 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_61) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_34;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_11) {
        vlSelfRef.VecAlu__DOT___zz_add_result_1_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_11_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_add_result_1_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_23));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_11_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_12 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_12));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_12 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_12));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_37 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_12)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_37)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_36 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_37))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_12 = (1U 
                                                   & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_25) 
                                                      >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_25;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_8) {
        vlSelfRef.VecAlu__DOT___zz_add_result_0_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_8_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_add_result_0_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_17));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_8_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_9 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_9));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_9 = VL_LTS_III(10, 0U, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_9));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29_1 
        = (0x000003ffU & vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29_2);
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_28 
        = ((~ (IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l457_9)) 
           & ((0x17U >= (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_28)) 
              & (vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_27 
                 >> (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_28))));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_9 = (1U 
                                                  & ((IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_19) 
                                                     >> 0x0000000aU));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_14_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_14_2;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_46;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_15) {
        vlSelfRef.VecAlu__DOT___zz_sub_result_2_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_15_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_sub_result_2_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_31));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_15_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_17_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_17_2;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_55;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_18) {
        vlSelfRef.VecAlu__DOT___zz_sub_result_3_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_18_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_sub_result_3_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_37));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_18_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_20_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_20_2;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_64;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_21) {
        vlSelfRef.VecAlu__DOT___zz_sub_result_4_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_21_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_sub_result_4_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_43));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_21_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_23_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_23_2;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_73;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_24) {
        vlSelfRef.VecAlu__DOT___zz_sub_result_5_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_24_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_sub_result_5_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_49));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_24_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_26_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_26_2;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_82;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_27) {
        vlSelfRef.VecAlu__DOT___zz_sub_result_6_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_27_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_sub_result_6_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_55));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_27_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_29_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_29_2;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_91;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_30) {
        vlSelfRef.VecAlu__DOT___zz_sub_result_7_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_30_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_sub_result_7_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_61));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_30_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_11_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_11_2;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_37;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_12) {
        vlSelfRef.VecAlu__DOT___zz_sub_result_1_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_12_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_sub_result_1_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_25));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_12_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_8_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_8_2;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29_4 
        = vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_28;
    if (vlSelfRef.VecAlu__DOT__when_Fp16Ops_l440_9) {
        vlSelfRef.VecAlu__DOT___zz_sub_result_0_2 = 0U;
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_9_2 = 1U;
    } else {
        vlSelfRef.VecAlu__DOT___zz_sub_result_0_2 = 
            (0x000003ffU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l440_19));
        vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_9_2 = 0U;
    }
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_44 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_44_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_14 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_14_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_15_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_15_2;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_53 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_53_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_17 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_17_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_18_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_18_2;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_62 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_62_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_20 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_20_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_21_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_21_2;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_71 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_71_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_23 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_23_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_24_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_24_2;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_80 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_80_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_26 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_26_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_27_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_27_2;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_89 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_89_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_29 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_29_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_30_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_30_2;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_35 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_35_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_11 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_11_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_12_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_12_2;
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_26 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_26_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_8 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_8_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29_3 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29_4;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_9_1 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_9_2;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_14 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_44));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_14 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_14) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_14)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_47 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_47_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_15 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_15_1;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_17 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_53));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_17 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_17) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_17)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_56 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_56_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_18 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_18_1;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_20 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_62));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_20 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_20) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_20)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_65 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_65_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_21 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_21_1;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_23 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_71));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_23 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_23) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_23)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_74 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_74_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_24 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_24_1;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_26 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_80));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_26 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_26) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_26)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_83 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_83_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_27 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_27_1;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_29 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_89));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_29 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_29) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_29)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_92 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_92_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_30 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_30_1;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_11 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_35));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_11 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_11) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_11)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_38 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_38_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_12 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_12_1;
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_8 = (0x0400U 
                                                  <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_26));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_8 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_8) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_8)));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_29 
        = (0x000007ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l463_29_3)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_9 
        = vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_9_1;
    vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_2 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_14));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_14 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_14));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_15 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_47));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_15 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_15) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_15)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_3 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_17));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_17 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_17));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_18 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_56));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_18 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_18) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_18)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_4 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_20));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_20 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_20));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_21 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_65));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_21 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_21) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_21)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_5 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_23));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_23 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_23));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_24 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_74));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_24 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_24) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_24)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_6 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_26));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_26 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_26));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_27 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_83));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_27 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_27) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_27)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_7 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_29));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_29 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_29));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_30 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_92));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_30 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_30) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_30)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_1 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_11));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_11 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_11));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_12 = (0x0400U 
                                                   <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_38));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_12 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_12) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_12)));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_0 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_8));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_8 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_8));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_9 = (0x0400U 
                                                  <= (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_29));
    vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_9 
        = (0x000003ffU & ((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_when_Fp16Ops_l445_9) 
                          + (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l431_9)));
    vlSelfRef.VecAlu__DOT___zz_add_result_2 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_14)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_14)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_2_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_14)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_2_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_14)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_2_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_14)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_14)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_2_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_2_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_2) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_add_result_2_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_14)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_2_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_14)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_2_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_2_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_44))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_2 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_15));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_15 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_15));
    vlSelfRef.VecAlu__DOT___zz_add_result_3 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_17)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_17)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_3_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_17)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_3_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_17)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_3_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_17)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_17)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_3_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_3_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_3) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_add_result_3_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_17)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_3_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_17)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_3_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_3_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_53))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_3 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_18));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_18 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_18));
    vlSelfRef.VecAlu__DOT___zz_add_result_4 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_20)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_20)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_4_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_20)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_4_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_20)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_4_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_20)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_20)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_4_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_4_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_4) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_add_result_4_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_20)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_4_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_20)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_4_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_4_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_62))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_4 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_21));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_21 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_21));
    vlSelfRef.VecAlu__DOT___zz_add_result_5 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_23)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_23)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_5_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_23)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_5_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_23)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_5_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_23)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_23)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_5_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_5_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_5) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_add_result_5_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_23)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_5_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_23)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_5_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_5_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_71))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_5 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_24));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_24 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_24));
    vlSelfRef.VecAlu__DOT___zz_add_result_6 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_26)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_26)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_6_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_26)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_6_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_26)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_6_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_26)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_26)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_6_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_6_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_6) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_add_result_6_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_26)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_6_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_26)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_6_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_6_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_80))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_6 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_27));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_27 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_27));
    vlSelfRef.VecAlu__DOT___zz_add_result_7 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_29)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_29)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_7_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_29)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_7_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_29)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_7_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_29)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_29)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_7_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_7_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_7) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_add_result_7_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_29)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_7_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_29)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_7_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_7_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_89))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_7 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_30));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_30 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_30));
    vlSelfRef.VecAlu__DOT___zz_add_result_1 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_11)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_11)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_1_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_11)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_1_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_11)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_1_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_11)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_11)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_1_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_1_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_1) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_add_result_1_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_11)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_1_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_11)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_1_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_1_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_35))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_1 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_12));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_12 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_12));
    vlSelfRef.VecAlu__DOT___zz_add_result_0 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_8)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_8)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_0_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_8)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_0_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_8)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_0_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_8)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_8)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_0_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_0_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_add_result_0) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_add_result_0_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_8)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_0_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_8)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_0_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_add_result_0_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_26))))))))));
    vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_0 
        = (0x0000001fU & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_9));
    vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_9 = VL_LTES_III(10, 0x001fU, (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l445_9));
    vlSelfRef.VecAlu__DOT__add_result_2 = vlSelfRef.VecAlu__DOT___zz_add_result_2;
    vlSelfRef.VecAlu__DOT___zz_sub_result_2 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_15)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_15)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_2_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_15)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_2_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_15)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_2_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_15)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_15)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_2_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_2_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_2) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_2_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_15)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_2_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_15)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_2_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_2_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_47))))))))));
    vlSelfRef.VecAlu__DOT__add_result_3 = vlSelfRef.VecAlu__DOT___zz_add_result_3;
    vlSelfRef.VecAlu__DOT___zz_sub_result_3 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_18)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_18)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_3_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_18)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_3_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_18)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_3_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_18)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_18)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_3_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_3_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_3) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_3_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_18)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_3_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_18)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_3_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_3_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_56))))))))));
    vlSelfRef.VecAlu__DOT__add_result_4 = vlSelfRef.VecAlu__DOT___zz_add_result_4;
    vlSelfRef.VecAlu__DOT___zz_sub_result_4 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_21)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_21)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_4_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_21)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_4_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_21)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_4_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_21)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_21)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_4_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_4_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_4) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_4_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_21)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_4_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_21)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_4_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_4_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_65))))))))));
    vlSelfRef.VecAlu__DOT__add_result_5 = vlSelfRef.VecAlu__DOT___zz_add_result_5;
    vlSelfRef.VecAlu__DOT___zz_sub_result_5 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_24)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_24)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_5_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_24)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_5_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_24)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_5_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_24)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_24)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_5_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_5_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_5) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_5_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_24)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_5_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_24)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_5_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_5_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_74))))))))));
    vlSelfRef.VecAlu__DOT__add_result_6 = vlSelfRef.VecAlu__DOT___zz_add_result_6;
    vlSelfRef.VecAlu__DOT___zz_sub_result_6 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_27)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_27)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_6_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_27)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_6_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_27)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_6_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_27)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_27)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_6_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_6_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_6) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_6_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_27)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_6_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_27)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_6_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_6_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_83))))))))));
    vlSelfRef.VecAlu__DOT__add_result_7 = vlSelfRef.VecAlu__DOT___zz_add_result_7;
    vlSelfRef.VecAlu__DOT___zz_sub_result_7 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_30)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_30)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_7_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_30)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_7_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_30)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_7_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_30)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_30)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_7_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_7_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_7) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_7_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_30)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_7_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_30)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_7_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_7_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_92))))))))));
    vlSelfRef.VecAlu__DOT__add_result_1 = vlSelfRef.VecAlu__DOT___zz_add_result_1;
    vlSelfRef.VecAlu__DOT___zz_sub_result_1 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_12)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_12)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_1_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_12)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_1_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_12)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_1_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_12)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_12)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_1_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_1_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_1) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_1_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_12)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_1_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_12)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_1_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_1_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_38))))))))));
    vlSelfRef.VecAlu__DOT__add_result_0 = vlSelfRef.VecAlu__DOT___zz_add_result_0;
    vlSelfRef.VecAlu__DOT___zz_sub_result_0 = ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l421_9)
                                                ? 0x7e00U
                                                : ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l423_9)
                                                    ? 
                                                   (0x7c00U 
                                                    | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_0_1) 
                                                       << 0x0000000fU))
                                                    : 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l425_9)
                                                     ? 
                                                    ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_0_1) 
                                                     << 0x0000000fU)
                                                     : 
                                                    ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l431_9)
                                                      ? 
                                                     (0x7c00U 
                                                      | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_0_1) 
                                                         << 0x0000000fU))
                                                      : 
                                                     ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l433_9)
                                                       ? 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l445_9)
                                                        ? 
                                                       (0x7c00U 
                                                        | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_0_1) 
                                                           << 0x0000000fU))
                                                        : 
                                                       (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_0_1) 
                                                         << 0x0000000fU) 
                                                        | (((IData)(vlSelfRef.VecAlu__DOT___zz___05Fzz_sub_result_0) 
                                                            << 0x0000000aU) 
                                                           | (IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_0_2))))
                                                       : 
                                                      ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l450_9)
                                                        ? 
                                                       ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_0_1) 
                                                        << 0x0000000fU)
                                                        : 
                                                       ((IData)(vlSelfRef.VecAlu__DOT__when_Fp16Ops_l463_9)
                                                         ? 
                                                        (0x0400U 
                                                         | ((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_0_1) 
                                                            << 0x0000000fU))
                                                         : 
                                                        (((IData)(vlSelfRef.VecAlu__DOT___zz_sub_result_0_1) 
                                                          << 0x0000000fU) 
                                                         | (0x000003ffU 
                                                            & (IData)(vlSelfRef.VecAlu__DOT___zz_when_Fp16Ops_l463_29))))))))));
    vlSelfRef.VecAlu__DOT__sub_result_2 = vlSelfRef.VecAlu__DOT___zz_sub_result_2;
    vlSelfRef.VecAlu__DOT__sub_result_3 = vlSelfRef.VecAlu__DOT___zz_sub_result_3;
    vlSelfRef.VecAlu__DOT__sub_result_4 = vlSelfRef.VecAlu__DOT___zz_sub_result_4;
    vlSelfRef.VecAlu__DOT__sub_result_5 = vlSelfRef.VecAlu__DOT___zz_sub_result_5;
    vlSelfRef.VecAlu__DOT__sub_result_6 = vlSelfRef.VecAlu__DOT___zz_sub_result_6;
    vlSelfRef.VecAlu__DOT__sub_result_7 = vlSelfRef.VecAlu__DOT___zz_sub_result_7;
    vlSelfRef.VecAlu__DOT__sub_result_1 = vlSelfRef.VecAlu__DOT___zz_sub_result_1;
    vlSelfRef.VecAlu__DOT__sub_result_0 = vlSelfRef.VecAlu__DOT___zz_sub_result_0;
    vlSelfRef.VecAlu__DOT__s0_result_2 = 0U;
    vlSelfRef.VecAlu__DOT__s0_result_3 = 0U;
    vlSelfRef.VecAlu__DOT__s0_result_4 = 0U;
    vlSelfRef.VecAlu__DOT__s0_result_5 = 0U;
    vlSelfRef.VecAlu__DOT__s0_result_6 = 0U;
    vlSelfRef.VecAlu__DOT__s0_result_7 = 0U;
    vlSelfRef.VecAlu__DOT__s0_result_1 = 0U;
    vlSelfRef.VecAlu__DOT__s0_result_0 = 0U;
    if ((0U == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
        vlSelfRef.VecAlu__DOT__s0_fp32_result_2 = vlSelfRef.VecAlu__DOT__fp32_add_r_2;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_3 = vlSelfRef.VecAlu__DOT__fp32_add_r_3;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_4 = vlSelfRef.VecAlu__DOT__fp32_add_r_4;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_5 = vlSelfRef.VecAlu__DOT__fp32_add_r_5;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_6 = vlSelfRef.VecAlu__DOT__fp32_add_r_6;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_7 = vlSelfRef.VecAlu__DOT__fp32_add_r_7;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_1 = vlSelfRef.VecAlu__DOT__fp32_add_r_1;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_0 = vlSelfRef.VecAlu__DOT__fp32_add_r_0;
        vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__add_result_2;
        vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__add_result_3;
        vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__add_result_4;
        vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__add_result_5;
        vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__add_result_6;
        vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__add_result_7;
        vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__add_result_1;
        vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__add_result_0;
    } else if ((1U == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
        vlSelfRef.VecAlu__DOT__s0_fp32_result_2 = vlSelfRef.VecAlu__DOT__fp32_sub_r_2;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_3 = vlSelfRef.VecAlu__DOT__fp32_sub_r_3;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_4 = vlSelfRef.VecAlu__DOT__fp32_sub_r_4;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_5 = vlSelfRef.VecAlu__DOT__fp32_sub_r_5;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_6 = vlSelfRef.VecAlu__DOT__fp32_sub_r_6;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_7 = vlSelfRef.VecAlu__DOT__fp32_sub_r_7;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_1 = vlSelfRef.VecAlu__DOT__fp32_sub_r_1;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_0 = vlSelfRef.VecAlu__DOT__fp32_sub_r_0;
        vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__sub_result_2;
        vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__sub_result_3;
        vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__sub_result_4;
        vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__sub_result_5;
        vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__sub_result_6;
        vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__sub_result_7;
        vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__sub_result_1;
        vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__sub_result_0;
    } else if ((2U == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
        vlSelfRef.VecAlu__DOT__s0_fp32_result_2 = vlSelfRef.VecAlu__DOT__fp32_mul_r_2;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_3 = vlSelfRef.VecAlu__DOT__fp32_mul_r_3;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_4 = vlSelfRef.VecAlu__DOT__fp32_mul_r_4;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_5 = vlSelfRef.VecAlu__DOT__fp32_mul_r_5;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_6 = vlSelfRef.VecAlu__DOT__fp32_mul_r_6;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_7 = vlSelfRef.VecAlu__DOT__fp32_mul_r_7;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_1 = vlSelfRef.VecAlu__DOT__fp32_mul_r_1;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_0 = vlSelfRef.VecAlu__DOT__fp32_mul_r_0;
        vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__mul_result_2;
        vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__mul_result_3;
        vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__mul_result_4;
        vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__mul_result_5;
        vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__mul_result_6;
        vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__mul_result_7;
        vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__mul_result_1;
        vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__mul_result_0;
    } else if ((4U == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
        vlSelfRef.VecAlu__DOT__s0_fp32_result_2 = vlSelfRef.VecAlu__DOT__fp32_max_r_2;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_3 = vlSelfRef.VecAlu__DOT__fp32_max_r_3;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_4 = vlSelfRef.VecAlu__DOT__fp32_max_r_4;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_5 = vlSelfRef.VecAlu__DOT__fp32_max_r_5;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_6 = vlSelfRef.VecAlu__DOT__fp32_max_r_6;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_7 = vlSelfRef.VecAlu__DOT__fp32_max_r_7;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_1 = vlSelfRef.VecAlu__DOT__fp32_max_r_1;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_0 = vlSelfRef.VecAlu__DOT__fp32_max_r_0;
        vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__max_result_2;
        vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__max_result_3;
        vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__max_result_4;
        vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__max_result_5;
        vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__max_result_6;
        vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__max_result_7;
        vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__max_result_1;
        vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__max_result_0;
    } else if ((5U == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
        vlSelfRef.VecAlu__DOT__s0_fp32_result_2 = vlSelfRef.VecAlu__DOT__fp32_min_r_2;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_3 = vlSelfRef.VecAlu__DOT__fp32_min_r_3;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_4 = vlSelfRef.VecAlu__DOT__fp32_min_r_4;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_5 = vlSelfRef.VecAlu__DOT__fp32_min_r_5;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_6 = vlSelfRef.VecAlu__DOT__fp32_min_r_6;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_7 = vlSelfRef.VecAlu__DOT__fp32_min_r_7;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_1 = vlSelfRef.VecAlu__DOT__fp32_min_r_1;
        vlSelfRef.VecAlu__DOT__s0_fp32_result_0 = vlSelfRef.VecAlu__DOT__fp32_min_r_0;
        vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__min_result_2;
        vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__min_result_3;
        vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__min_result_4;
        vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__min_result_5;
        vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__min_result_6;
        vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__min_result_7;
        vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__min_result_1;
        vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__min_result_0;
    } else if ((6U == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
        vlSelfRef.VecAlu__DOT__s0_fp32_result_2 = (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT__a_fp32_2);
        vlSelfRef.VecAlu__DOT__s0_fp32_result_3 = (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT__a_fp32_3);
        vlSelfRef.VecAlu__DOT__s0_fp32_result_4 = (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT__a_fp32_4);
        vlSelfRef.VecAlu__DOT__s0_fp32_result_5 = (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT__a_fp32_5);
        vlSelfRef.VecAlu__DOT__s0_fp32_result_6 = (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT__a_fp32_6);
        vlSelfRef.VecAlu__DOT__s0_fp32_result_7 = (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT__a_fp32_7);
        vlSelfRef.VecAlu__DOT__s0_fp32_result_1 = (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT__a_fp32_1);
        vlSelfRef.VecAlu__DOT__s0_fp32_result_0 = (0x7fffffffU 
                                                   & vlSelfRef.VecAlu__DOT__a_fp32_0);
        vlSelfRef.VecAlu__DOT__s0_result_2 = (0x00007fffU 
                                              & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_2));
        vlSelfRef.VecAlu__DOT__s0_result_3 = (0x00007fffU 
                                              & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_3));
        vlSelfRef.VecAlu__DOT__s0_result_4 = (0x00007fffU 
                                              & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_4));
        vlSelfRef.VecAlu__DOT__s0_result_5 = (0x00007fffU 
                                              & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_5));
        vlSelfRef.VecAlu__DOT__s0_result_6 = (0x00007fffU 
                                              & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_6));
        vlSelfRef.VecAlu__DOT__s0_result_7 = (0x00007fffU 
                                              & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_7));
        vlSelfRef.VecAlu__DOT__s0_result_1 = (0x00007fffU 
                                              & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_1));
        vlSelfRef.VecAlu__DOT__s0_result_0 = (0x00007fffU 
                                              & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_0));
    } else if ((7U == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
        vlSelfRef.VecAlu__DOT__s0_fp32_result_2 = (
                                                   ((~ 
                                                     (vlSelfRef.VecAlu__DOT__a_fp32_2 
                                                      >> 0x1fU)) 
                                                    << 0x0000001fU) 
                                                   | (0x7fffffffU 
                                                      & vlSelfRef.VecAlu__DOT__a_fp32_2));
        vlSelfRef.VecAlu__DOT__s0_fp32_result_3 = (
                                                   ((~ 
                                                     (vlSelfRef.VecAlu__DOT__a_fp32_3 
                                                      >> 0x1fU)) 
                                                    << 0x0000001fU) 
                                                   | (0x7fffffffU 
                                                      & vlSelfRef.VecAlu__DOT__a_fp32_3));
        vlSelfRef.VecAlu__DOT__s0_fp32_result_4 = (
                                                   ((~ 
                                                     (vlSelfRef.VecAlu__DOT__a_fp32_4 
                                                      >> 0x1fU)) 
                                                    << 0x0000001fU) 
                                                   | (0x7fffffffU 
                                                      & vlSelfRef.VecAlu__DOT__a_fp32_4));
        vlSelfRef.VecAlu__DOT__s0_fp32_result_5 = (
                                                   ((~ 
                                                     (vlSelfRef.VecAlu__DOT__a_fp32_5 
                                                      >> 0x1fU)) 
                                                    << 0x0000001fU) 
                                                   | (0x7fffffffU 
                                                      & vlSelfRef.VecAlu__DOT__a_fp32_5));
        vlSelfRef.VecAlu__DOT__s0_fp32_result_6 = (
                                                   ((~ 
                                                     (vlSelfRef.VecAlu__DOT__a_fp32_6 
                                                      >> 0x1fU)) 
                                                    << 0x0000001fU) 
                                                   | (0x7fffffffU 
                                                      & vlSelfRef.VecAlu__DOT__a_fp32_6));
        vlSelfRef.VecAlu__DOT__s0_fp32_result_7 = (
                                                   ((~ 
                                                     (vlSelfRef.VecAlu__DOT__a_fp32_7 
                                                      >> 0x1fU)) 
                                                    << 0x0000001fU) 
                                                   | (0x7fffffffU 
                                                      & vlSelfRef.VecAlu__DOT__a_fp32_7));
        vlSelfRef.VecAlu__DOT__s0_fp32_result_1 = (
                                                   ((~ 
                                                     (vlSelfRef.VecAlu__DOT__a_fp32_1 
                                                      >> 0x1fU)) 
                                                    << 0x0000001fU) 
                                                   | (0x7fffffffU 
                                                      & vlSelfRef.VecAlu__DOT__a_fp32_1));
        vlSelfRef.VecAlu__DOT__s0_fp32_result_0 = (
                                                   ((~ 
                                                     (vlSelfRef.VecAlu__DOT__a_fp32_0 
                                                      >> 0x1fU)) 
                                                    << 0x0000001fU) 
                                                   | (0x7fffffffU 
                                                      & vlSelfRef.VecAlu__DOT__a_fp32_0));
        vlSelfRef.VecAlu__DOT__s0_result_2 = ((0x00008000U 
                                               & ((~ 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__a_lanes_2) 
                                                    >> 0x0000000fU)) 
                                                  << 0x0000000fU)) 
                                              | (0x00007fffU 
                                                 & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_2)));
        vlSelfRef.VecAlu__DOT__s0_result_3 = ((0x00008000U 
                                               & ((~ 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__a_lanes_3) 
                                                    >> 0x0000000fU)) 
                                                  << 0x0000000fU)) 
                                              | (0x00007fffU 
                                                 & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_3)));
        vlSelfRef.VecAlu__DOT__s0_result_4 = ((0x00008000U 
                                               & ((~ 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__a_lanes_4) 
                                                    >> 0x0000000fU)) 
                                                  << 0x0000000fU)) 
                                              | (0x00007fffU 
                                                 & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_4)));
        vlSelfRef.VecAlu__DOT__s0_result_5 = ((0x00008000U 
                                               & ((~ 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__a_lanes_5) 
                                                    >> 0x0000000fU)) 
                                                  << 0x0000000fU)) 
                                              | (0x00007fffU 
                                                 & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_5)));
        vlSelfRef.VecAlu__DOT__s0_result_6 = ((0x00008000U 
                                               & ((~ 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__a_lanes_6) 
                                                    >> 0x0000000fU)) 
                                                  << 0x0000000fU)) 
                                              | (0x00007fffU 
                                                 & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_6)));
        vlSelfRef.VecAlu__DOT__s0_result_7 = ((0x00008000U 
                                               & ((~ 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__a_lanes_7) 
                                                    >> 0x0000000fU)) 
                                                  << 0x0000000fU)) 
                                              | (0x00007fffU 
                                                 & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_7)));
        vlSelfRef.VecAlu__DOT__s0_result_1 = ((0x00008000U 
                                               & ((~ 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__a_lanes_1) 
                                                    >> 0x0000000fU)) 
                                                  << 0x0000000fU)) 
                                              | (0x00007fffU 
                                                 & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_1)));
        vlSelfRef.VecAlu__DOT__s0_result_0 = ((0x00008000U 
                                               & ((~ 
                                                   ((IData)(vlSelfRef.VecAlu__DOT__a_lanes_0) 
                                                    >> 0x0000000fU)) 
                                                  << 0x0000000fU)) 
                                              | (0x00007fffU 
                                                 & (IData)(vlSelfRef.VecAlu__DOT__a_lanes_0)));
    } else {
        if ((0x0eU == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
            vlSelfRef.VecAlu__DOT__s0_fp32_result_2 
                = vlSelfRef.VecAlu__DOT__fp32_scale_r_2;
            vlSelfRef.VecAlu__DOT__s0_fp32_result_3 
                = vlSelfRef.VecAlu__DOT__fp32_scale_r_3;
            vlSelfRef.VecAlu__DOT__s0_fp32_result_4 
                = vlSelfRef.VecAlu__DOT__fp32_scale_r_4;
            vlSelfRef.VecAlu__DOT__s0_fp32_result_5 
                = vlSelfRef.VecAlu__DOT__fp32_scale_r_5;
            vlSelfRef.VecAlu__DOT__s0_fp32_result_6 
                = vlSelfRef.VecAlu__DOT__fp32_scale_r_6;
            vlSelfRef.VecAlu__DOT__s0_fp32_result_7 
                = vlSelfRef.VecAlu__DOT__fp32_scale_r_7;
            vlSelfRef.VecAlu__DOT__s0_fp32_result_1 
                = vlSelfRef.VecAlu__DOT__fp32_scale_r_1;
            vlSelfRef.VecAlu__DOT__s0_fp32_result_0 
                = vlSelfRef.VecAlu__DOT__fp32_scale_r_0;
        }
        if ((8U == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
            vlSelfRef.VecAlu__DOT__s0_result_2 = ((0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT__b_lanes_2))
                                                   ? 0U
                                                   : (IData)(vlSelfRef.VecAlu__DOT__a_lanes_2));
            vlSelfRef.VecAlu__DOT__s0_result_3 = ((0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT__b_lanes_3))
                                                   ? 0U
                                                   : (IData)(vlSelfRef.VecAlu__DOT__a_lanes_3));
            vlSelfRef.VecAlu__DOT__s0_result_4 = ((0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT__b_lanes_4))
                                                   ? 0U
                                                   : (IData)(vlSelfRef.VecAlu__DOT__a_lanes_4));
            vlSelfRef.VecAlu__DOT__s0_result_5 = ((0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT__b_lanes_5))
                                                   ? 0U
                                                   : (IData)(vlSelfRef.VecAlu__DOT__a_lanes_5));
            vlSelfRef.VecAlu__DOT__s0_result_6 = ((0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT__b_lanes_6))
                                                   ? 0U
                                                   : (IData)(vlSelfRef.VecAlu__DOT__a_lanes_6));
            vlSelfRef.VecAlu__DOT__s0_result_7 = ((0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT__b_lanes_7))
                                                   ? 0U
                                                   : (IData)(vlSelfRef.VecAlu__DOT__a_lanes_7));
            vlSelfRef.VecAlu__DOT__s0_result_1 = ((0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT__b_lanes_1))
                                                   ? 0U
                                                   : (IData)(vlSelfRef.VecAlu__DOT__a_lanes_1));
            vlSelfRef.VecAlu__DOT__s0_result_0 = ((0U 
                                                   == (IData)(vlSelfRef.VecAlu__DOT__b_lanes_0))
                                                   ? 0U
                                                   : (IData)(vlSelfRef.VecAlu__DOT__a_lanes_0));
        } else if ((9U == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
            vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__gather_result_2;
            vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__gather_result_3;
            vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__gather_result_4;
            vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__gather_result_5;
            vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__gather_result_6;
            vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__gather_result_7;
            vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__gather_result_1;
            vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__gather_result_0;
        } else if ((0x0aU == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
            vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__scatter_result_2;
            vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__scatter_result_3;
            vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__scatter_result_4;
            vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__scatter_result_5;
            vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__scatter_result_6;
            vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__scatter_result_7;
            vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__scatter_result_1;
            vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__scatter_result_0;
        } else if ((0x0bU == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
            vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__clamp_result_2;
            vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__clamp_result_3;
            vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__clamp_result_4;
            vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__clamp_result_5;
            vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__clamp_result_6;
            vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__clamp_result_7;
            vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__clamp_result_1;
            vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__clamp_result_0;
        } else if ((0x0cU == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
            vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__cast_i4_f16_result_2;
            vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__cast_i4_f16_result_3;
            vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__cast_i4_f16_result_4;
            vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__cast_i4_f16_result_5;
            vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__cast_i4_f16_result_6;
            vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__cast_i4_f16_result_7;
            vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__cast_i4_f16_result_1;
            vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__cast_i4_f16_result_0;
        } else if ((0x0dU == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
            vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__cast_f16_i4_result_2;
            vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__cast_f16_i4_result_3;
            vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__cast_f16_i4_result_4;
            vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__cast_f16_i4_result_5;
            vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__cast_f16_i4_result_6;
            vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__cast_f16_i4_result_7;
            vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__cast_f16_i4_result_1;
            vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__cast_f16_i4_result_0;
        } else if ((0x0eU == (IData)(vlSelfRef.VecAlu__DOT__opcodeReg))) {
            vlSelfRef.VecAlu__DOT__s0_result_2 = vlSelfRef.VecAlu__DOT__scale_result_2;
            vlSelfRef.VecAlu__DOT__s0_result_3 = vlSelfRef.VecAlu__DOT__scale_result_3;
            vlSelfRef.VecAlu__DOT__s0_result_4 = vlSelfRef.VecAlu__DOT__scale_result_4;
            vlSelfRef.VecAlu__DOT__s0_result_5 = vlSelfRef.VecAlu__DOT__scale_result_5;
            vlSelfRef.VecAlu__DOT__s0_result_6 = vlSelfRef.VecAlu__DOT__scale_result_6;
            vlSelfRef.VecAlu__DOT__s0_result_7 = vlSelfRef.VecAlu__DOT__scale_result_7;
            vlSelfRef.VecAlu__DOT__s0_result_1 = vlSelfRef.VecAlu__DOT__scale_result_1;
            vlSelfRef.VecAlu__DOT__s0_result_0 = vlSelfRef.VecAlu__DOT__scale_result_0;
        }
    }
}

void Vtop___024root___nba_sequent__TOP__0(Vtop___024root* vlSelf);
void Vtop___024root___nba_sequent__TOP__1(Vtop___024root* vlSelf);
void Vtop___024root___nba_sequent__TOP__2(Vtop___024root* vlSelf);

void Vtop___024root___eval_nba(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_nba\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if ((3ULL & vlSelfRef.__VnbaTriggered[0U])) {
        Vtop___024root___nba_sequent__TOP__0(vlSelf);
        Vtop___024root___nba_sequent__TOP__1(vlSelf);
        Vtop___024root___nba_sequent__TOP__2(vlSelf);
        Vtop___024root___nba_sequent__TOP__3(vlSelf);
    }
}

void Vtop___024root___trigger_orInto__act_vec_vec(VlUnpacked<QData/*63:0*/, 1> &out, const VlUnpacked<QData/*63:0*/, 1> &in) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___trigger_orInto__act_vec_vec\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = (out[n] | in[n]);
        n = ((IData)(1U) + n);
    } while ((0U >= n));
}

void Vtop___024root___eval_triggers_vec__act(Vtop___024root* vlSelf);
#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__act(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG

bool Vtop___024root___eval_phase__act(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_phase__act\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    Vtop___024root___eval_triggers_vec__act(vlSelf);
#ifdef VL_DEBUG
    if (VL_UNLIKELY(vlSymsp->_vm_contextp__->debug())) {
        Vtop___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
    }
#endif
    Vtop___024root___trigger_orInto__act_vec_vec(vlSelfRef.__VnbaTriggered, vlSelfRef.__VactTriggered);
    return (0U);
}

void Vtop___024root___trigger_clear__act(VlUnpacked<QData/*63:0*/, 1> &out) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___trigger_clear__act\n"); );
    // Locals
    IData/*31:0*/ n;
    // Body
    n = 0U;
    do {
        out[n] = 0ULL;
        n = ((IData)(1U) + n);
    } while ((1U > n));
}

bool Vtop___024root___trigger_anySet__act(const VlUnpacked<QData/*63:0*/, 1> &in);

bool Vtop___024root___eval_phase__nba(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_phase__nba\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    CData/*0:0*/ __VnbaExecute;
    // Body
    __VnbaExecute = Vtop___024root___trigger_anySet__act(vlSelfRef.__VnbaTriggered);
    if (__VnbaExecute) {
        Vtop___024root___eval_nba(vlSelf);
        Vtop___024root___trigger_clear__act(vlSelfRef.__VnbaTriggered);
    }
    return (__VnbaExecute);
}

#ifdef VL_DEBUG
VL_ATTR_COLD void Vtop___024root___dump_triggers__ico(const VlUnpacked<QData/*63:0*/, 1> &triggers, const std::string &tag);
#endif  // VL_DEBUG
bool Vtop___024root___eval_phase__ico(Vtop___024root* vlSelf);

void Vtop___024root___eval(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Locals
    IData/*31:0*/ __VicoIterCount;
    IData/*31:0*/ __VnbaIterCount;
    // Body
    __VicoIterCount = 0U;
    vlSelfRef.__VicoFirstIteration = 1U;
    do {
        if (VL_UNLIKELY(((0x00002710U < __VicoIterCount)))) {
#ifdef VL_DEBUG
            Vtop___024root___dump_triggers__ico(vlSelfRef.__VicoTriggered, "ico"s);
#endif
            VL_FATAL_MT("/root/gaojian/working/pllu-chip/test/cocotb_tests/../../rtl/gen/VecAlu.v", 7, "", "DIDNOTCONVERGE: Input combinational region did not converge after '--converge-limit' of 10000 tries");
        }
        __VicoIterCount = ((IData)(1U) + __VicoIterCount);
        vlSelfRef.__VicoPhaseResult = Vtop___024root___eval_phase__ico(vlSelf);
        vlSelfRef.__VicoFirstIteration = 0U;
    } while (vlSelfRef.__VicoPhaseResult);
    __VnbaIterCount = 0U;
    do {
        if (VL_UNLIKELY(((0x00002710U < __VnbaIterCount)))) {
#ifdef VL_DEBUG
            Vtop___024root___dump_triggers__act(vlSelfRef.__VnbaTriggered, "nba"s);
#endif
            VL_FATAL_MT("/root/gaojian/working/pllu-chip/test/cocotb_tests/../../rtl/gen/VecAlu.v", 7, "", "DIDNOTCONVERGE: NBA region did not converge after '--converge-limit' of 10000 tries");
        }
        __VnbaIterCount = ((IData)(1U) + __VnbaIterCount);
        vlSelfRef.__VactIterCount = 0U;
        do {
            if (VL_UNLIKELY(((0x00002710U < vlSelfRef.__VactIterCount)))) {
#ifdef VL_DEBUG
                Vtop___024root___dump_triggers__act(vlSelfRef.__VactTriggered, "act"s);
#endif
                VL_FATAL_MT("/root/gaojian/working/pllu-chip/test/cocotb_tests/../../rtl/gen/VecAlu.v", 7, "", "DIDNOTCONVERGE: Active region did not converge after '--converge-limit' of 10000 tries");
            }
            vlSelfRef.__VactIterCount = ((IData)(1U) 
                                         + vlSelfRef.__VactIterCount);
            vlSelfRef.__VactPhaseResult = Vtop___024root___eval_phase__act(vlSelf);
        } while (vlSelfRef.__VactPhaseResult);
        vlSelfRef.__VnbaPhaseResult = Vtop___024root___eval_phase__nba(vlSelf);
    } while (vlSelfRef.__VnbaPhaseResult);
}

#ifdef VL_DEBUG
void Vtop___024root___eval_debug_assertions(Vtop___024root* vlSelf) {
    VL_DEBUG_IF(VL_DBG_MSGF("+    Vtop___024root___eval_debug_assertions\n"); );
    Vtop__Syms* const __restrict vlSymsp VL_ATTR_UNUSED = vlSelf->vlSymsp;
    auto& vlSelfRef = std::ref(*vlSelf).get();
    // Body
    if (VL_UNLIKELY(((vlSelfRef.io_start & 0xfeU)))) {
        Verilated::overWidthError("io_start");
    }
    if (VL_UNLIKELY(((vlSelfRef.io_opcode & 0xf0U)))) {
        Verilated::overWidthError("io_opcode");
    }
    if (VL_UNLIKELY(((vlSelfRef.io_input_fp32 & 0xfeU)))) {
        Verilated::overWidthError("io_input_fp32");
    }
    if (VL_UNLIKELY(((vlSelfRef.io_output_fp32 & 0xfeU)))) {
        Verilated::overWidthError("io_output_fp32");
    }
    if (VL_UNLIKELY(((vlSelfRef.clk & 0xfeU)))) {
        Verilated::overWidthError("clk");
    }
    if (VL_UNLIKELY(((vlSelfRef.reset & 0xfeU)))) {
        Verilated::overWidthError("reset");
    }
}
#endif  // VL_DEBUG
