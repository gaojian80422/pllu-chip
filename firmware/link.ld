MEMORY {
    SRAM (rwx) : ORIGIN = 0x00000000, LENGTH = 96K
}

SECTIONS {
    .text : {
        *(.text.start)
        *(.text*)
    } > SRAM
    .rodata : { *(.rodata*) } > SRAM
    .data : { *(.data*) } > SRAM
    .bss : {
        __bss_start = .;
        *(.bss*) *(COMMON)
        __bss_end = .;
    } > SRAM
    _stack_top = ORIGIN(SRAM) + LENGTH(SRAM);
}
