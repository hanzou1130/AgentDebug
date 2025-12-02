;-------------------------------------------------------------------------------
; RH850F1KMS-1 Startup Code
; Target: RH850F1KMS-1
; Toolchain: Renesas CC-RH
; Description: Startup assembly for RH850F1KMS-1 microcontroller
;-------------------------------------------------------------------------------

;-------------------------------------------------------------------------------
; Memory Map Definitions
;-------------------------------------------------------------------------------
; STACK_TOP is now defined by the .stack section end
; STACK_SIZE  .equ 0x1000          ; Stack size: 4KB

;-------------------------------------------------------------------------------
; External References
;-------------------------------------------------------------------------------
    .extern _main               ; C main function
    .extern _hdwinit            ; Hardware initialization (optional)
    .extern __sdata_start       ; Start of .data section in RAM
    .extern __sdata_end         ; End of .data section in RAM
    .extern __sbss_start        ; Start of .bss section
    .extern __sbss_end          ; End of .bss section
    .extern __sidata_start      ; Start of .data initial values in ROM

;-------------------------------------------------------------------------------
; Public Symbols
;-------------------------------------------------------------------------------
    .public _RESET
    .public _Dummy_Exception
    .public _stack_top

;-------------------------------------------------------------------------------
; Stack Section
;-------------------------------------------------------------------------------
    .section ".stack_section", bss
    .align 4
    .ds     0x1000              ; Reserve 4KB for stack
    .align 4
_stack_top:

;-------------------------------------------------------------------------------
; Reset Vector Section
;-------------------------------------------------------------------------------
    .section ".reset_vec", text
    .align 4
_RESET:
    jr32 _start                 ; Jump to startup code

;-------------------------------------------------------------------------------
; Exception Vector Table
;-------------------------------------------------------------------------------
    .section ".exception_vec", text
    .align 128                  ; Align to 0x80 (128)

; SYSERR (0x00)
    jr32 _Dummy_Exception
    .align 16

; FETRAP (0x10 - 0x1F)
    jr32 _Dummy_Exception
    .align 16
    jr32 _Dummy_Exception
    .align 16

; TRAP0 (0x40)
    .align 64
    jr32 _Dummy_Exception
    .align 4

; TRAP1 (0x50)
    .align 16
    jr32 _Dummy_Exception
    .align 4

; RIE (0x60)
    .align 16
    jr32 _Dummy_Exception
    .align 4

; FPP/FPI (0x70)
    .align 16
    jr32 _Dummy_Exception
    .align 4

; UCPOP (0x80)
    .align 16
    jr32 _Dummy_Exception
    .align 4

; MIP/MDP (0x90)
    .align 16
    jr32 _Dummy_Exception
    .align 4

; PIE (0xA0)
    .align 16
    jr32 _Dummy_Exception
    .align 4

; MAE (0xB0)
    .align 16
    jr32 _Dummy_Exception
    .align 4

; FENMI (0xC0)
    .align 16
    jr32 _Dummy_Exception
    .align 4

; FEINT (0xD0)
    .align 16
    jr32 _Dummy_Exception
    .align 4

; EIINTn (0xE0 - 0x1FF)
; We just put a few here for example, filling 288 is too long for manual unroll
; In real project, use macros or just let them be empty/default
    .align 16
    jr32 _Dummy_Exception   ; EIINT0
    .align 16
    jr32 _Dummy_Exception   ; EIINT1
    ; ... others ...

;-------------------------------------------------------------------------------
; Startup Code Section
;-------------------------------------------------------------------------------
    .section ".text", text
    .align 4

_start:
    ; Disable interrupts
    di

    ; Initialize stack pointer
    movhi HIGHW(_stack_top), r0, r6
    movea LOWW(_stack_top), r6, sp

    ; Clear BSS section
    movhi HIGHW(__sbss_start), r0, r6
    movea LOWW(__sbss_start), r6, r10    ; r10 = BSS start address
    movhi HIGHW(__sbss_end), r0, r6
    movea LOWW(__sbss_end), r6, r11      ; r11 = BSS end address
    br _bss_check

_bss_loop:
    st.w r0, 0[r10]                     ; Clear 4 bytes
    add 4, r10                          ; Increment address

_bss_check:
    cmp r11, r10                        ; Compare with end address
    bl _bss_loop                        ; Continue if r10 < r11 (unsigned)

    ; Copy DATA section from ROM to RAM
    movhi HIGHW(__sidata_start), r0, r6
    movea LOWW(__sidata_start), r6, r10  ; r10 = ROM data start
    movhi HIGHW(__sdata_start), r0, r6
    movea LOWW(__sdata_start), r6, r11   ; r11 = RAM data start
    movhi HIGHW(__sdata_end), r0, r6
    movea LOWW(__sdata_end), r6, r12     ; r12 = RAM data end
    br _data_check

_data_loop:
    ld.w 0[r10], r13                    ; Load from ROM
    st.w r13, 0[r11]                    ; Store to RAM
    add 4, r10                          ; Increment ROM address
    add 4, r11                          ; Increment RAM address

_data_check:
    cmp r12, r11                        ; Compare with end address
    bl _data_loop                       ; Continue if r11 < r12

    ; Call hardware initialization (if exists)
    ; We use direct jump if we know it exists, or check.
    ; Here we assume it exists as we defined it.
    jarl _hdwinit, lp

    ; Call main function
    jarl _main, lp

    ; If main returns, enter infinite loop
_exit_loop:
    br _exit_loop

;-------------------------------------------------------------------------------
; Dummy Exception Handler
;-------------------------------------------------------------------------------
    .align 4
_Dummy_Exception:
    br _Dummy_Exception             ; Infinite loop

;-------------------------------------------------------------------------------
; End of File
;-------------------------------------------------------------------------------

