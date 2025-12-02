/*******************************************************************************
 * RH850F1KMS-1 Linker Script
 * Target: RH850F1KMS-1
 * Toolchain: Renesas CC-RH
 * Description: Linker script for memory layout and section placement
 ******************************************************************************/

/*******************************************************************************
 * Memory Map
 ******************************************************************************/
MEMORY
{
    /* Code Flash: 2MB (0x00000000 - 0x001FFFFF) */
    FLASH (rx)  : ORIGIN = 0x00000000, LENGTH = 2M

    /* Global RAM: 96KB (0xFEDE0000 - 0xFEDF7FFF) */
    RAM (rwx)   : ORIGIN = 0xFEDE0000, LENGTH = 96K

    /* Local RAM: 32KB (0xFEDF8000 - 0xFEDFFFFF) */
    LRAM (rwx)  : ORIGIN = 0xFEDF8000, LENGTH = 32K
}

/*******************************************************************************
 * Section Definitions
 ******************************************************************************/
SECTIONS
{
    /***************************************************************************
     * Reset Vector Section (0x00000000)
     ***************************************************************************/
    .reset_vec 0x00000000 :
    {
        KEEP(*(.reset_vec))
    } > FLASH

    /***************************************************************************
     * Exception Vector Table (0x00000080)
     ***************************************************************************/
    .exception_vec 0x00000080 :
    {
        KEEP(*(.exception_vec))
    } > FLASH

    /***************************************************************************
     * Code Section
     ***************************************************************************/
    .text :
    {
        *(.text)
        *(.text.*)
        . = ALIGN(4);
    } > FLASH

    /***************************************************************************
     * Read-Only Data Section
     ***************************************************************************/
    .rodata :
    {
        *(.rodata)
        *(.rodata.*)
        . = ALIGN(4);
    } > FLASH

    /***************************************************************************
     * Constant Data Section
     ***************************************************************************/
    .const :
    {
        *(.const)
        *(.const.*)
        . = ALIGN(4);
    } > FLASH

    /***************************************************************************
     * Initialized Data Section (ROM to RAM copy)
     ***************************************************************************/
    .data :
    {
        __sdata_start = .;          /* Start of .data in RAM */
        *(.data)
        *(.data.*)
        . = ALIGN(4);
        __sdata_end = .;            /* End of .data in RAM */
    } > RAM AT > FLASH

    /* Store the ROM address of .data initial values */
    __sidata_start = LOADADDR(.data);

    /***************************************************************************
     * Uninitialized Data Section (BSS)
     ***************************************************************************/
    .bss :
    {
        __sbss_start = .;           /* Start of .bss */
        *(.bss)
        *(.bss.*)
        *(COMMON)
        . = ALIGN(4);
        __sbss_end = .;             /* End of .bss */
    } > RAM

    /***************************************************************************
     * Small Data Section (for GP-relative addressing)
     ***************************************************************************/
    .sdata :
    {
        __ssdata_start = .;
        *(.sdata)
        *(.sdata.*)
        . = ALIGN(4);
        __ssdata_end = .;
    } > RAM AT > FLASH

    __sisdata_start = LOADADDR(.sdata);

    /***************************************************************************
     * Small BSS Section
     ***************************************************************************/
    .sbss :
    {
        __ssbss_start = .;
        *(.sbss)
        *(.sbss.*)
        . = ALIGN(4);
        __ssbss_end = .;
    } > RAM

    /***************************************************************************
     * Stack Section (in Local RAM)
     ***************************************************************************/
    .stack (NOLOAD) :
    {
        . = ALIGN(4);
        __stack_start = .;
        . = . + 0x1000;             /* 4KB stack */
        __stack_end = .;
        _stack_top = .;
    } > LRAM

    /***************************************************************************
     * Heap Section (Optional)
     ***************************************************************************/
    .heap (NOLOAD) :
    {
        . = ALIGN(4);
        __heap_start = .;
        . = . + 0x2000;             /* 8KB heap */
        __heap_end = .;
    } > RAM

    /***************************************************************************
     * Debug Sections (not loaded to target)
     ***************************************************************************/
    .comment 0 : { *(.comment) }
    .debug_aranges 0 : { *(.debug_aranges) }
    .debug_info 0 : { *(.debug_info) *(.gnu.linkonce.wi.*) }
    .debug_abbrev 0 : { *(.debug_abbrev) }
    .debug_line 0 : { *(.debug_line) }
    .debug_frame 0 : { *(.debug_frame) }
    .debug_str 0 : { *(.debug_str) }
    .debug_loc 0 : { *(.debug_loc) }
    .debug_macinfo 0 : { *(.debug_macinfo) }
    .debug_ranges 0 : { *(.debug_ranges) }

    /***************************************************************************
     * Discard Sections
     ***************************************************************************/
    /DISCARD/ :
    {
        *(.note.GNU-stack)
        *(.gnu_debuglink)
        *(.gnu.lto_*)
    }
}

/*******************************************************************************
 * Symbol Exports
 ******************************************************************************/
/* Provide symbols for startup code */
PROVIDE(__sdata_start = ADDR(.data));
PROVIDE(__sdata_end = ADDR(.data) + SIZEOF(.data));
PROVIDE(__sidata_start = LOADADDR(.data));
PROVIDE(__sbss_start = ADDR(.bss));
PROVIDE(__sbss_end = ADDR(.bss) + SIZEOF(.bss));

/* End of memory markers */
PROVIDE(__flash_end = ORIGIN(FLASH) + LENGTH(FLASH));
PROVIDE(__ram_end = ORIGIN(RAM) + LENGTH(RAM));
PROVIDE(__lram_end = ORIGIN(LRAM) + LENGTH(LRAM));

/*******************************************************************************
 * End of Linker Script
 ******************************************************************************/
