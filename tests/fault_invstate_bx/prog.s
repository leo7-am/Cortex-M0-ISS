@ main(void) is not used: entry is _start.
@
@ fault_invstate_bx: BX to an address with bit 0 clear is an INVSTATE fault at the BX.
@ The call to show_one works first (BLX with bit 0 set), then the BX to an even address
@ faults. The BX does not retire, so it gets no trace line and nothing after it runs.
        .syntax unified
        .cpu    cortex-m0
        .thumb

        .section .vectors, "a"
        .word   0x20040000
        .word   _start

        .text
        .thumb_func
        .global _start
_start:
        ldr     r4, =show_one
        blx     r4                      @ fine: bit 0 is set
        ldr     r4, =show_one
        movs    r5, #1
        bics    r4, r5                  @ clear bit 0
        bx      r4                      @ FAULT INVSTATE here
        movs    r0, #'X'                @ never runs
        svc     #0x10
        movs    r0, #0
        svc     #0x00

        .thumb_func
show_one:
        movs    r0, #'1'
        svc     #0x10
        movs    r0, #10
        svc     #0x10
        bx      lr
        .ltorg
