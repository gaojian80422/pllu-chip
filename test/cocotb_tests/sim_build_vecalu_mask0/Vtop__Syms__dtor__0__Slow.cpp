// Verilated -*- C++ -*-
// DESCRIPTION: Verilator output: Symbol table implementation internals

#include "Vtop__pch.h"

void Vtop__Syms::Vtop__Syms__dtor__0() {
    // Tear down scope hierarchy
    __Vhier.remove(0, __Vscopep_VecAlu);
    // Clear keys from hierarchy map after values have been removed
    __Vhier.clear();
    // Tear down scopes
    VL_DO_CLEAR(delete __Vscopep_TOP, __Vscopep_TOP = nullptr);
    VL_DO_CLEAR(delete __Vscopep_VecAlu, __Vscopep_VecAlu = nullptr);
    // Tear down sub module instances
}
