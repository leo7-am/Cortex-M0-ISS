@ main(void) is not used: entry is _start.
@
@ reg_shifts: LSLS, LSRS, ASRS and RORS by a register holding 0, 31, 32, 33, 255
@ and 0x120 (only the bottom byte counts, so 0x20). The value is 0x80000001 so both the
@ top and bottom bits show up. Prints the four results in hex on one line per amount.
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
        ldr     r4, =0x80000001
        movs    r5, #0
        bl      shifts
        movs    r5, #31
        bl      shifts
        movs    r5, #32
        bl      shifts
        movs    r5, #33
        bl      shifts
        movs    r5, #255
        bl      shifts
        ldr     r5, =0x00000120         @ only the bottom byte counts: 0x20
        bl      shifts
        movs    r0, #0
        svc     #0x00

@ r4 = value, r5 = amount; prints lsl, lsr, asr and ror results
        .thumb_func
shifts: push    {lr}
        mov     r0, r4
        lsls    r0, r5
        svc     #0x13
        movs    r0, #32
        svc     #0x10
        mov     r0, r4
        lsrs    r0, r5
        svc     #0x13
        movs    r0, #32
        svc     #0x10
        mov     r0, r4
        asrs    r0, r5
        svc     #0x13
        movs    r0, #32
        svc     #0x10
        mov     r0, r4
        rors    r0, r5
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        pop     {pc}
        .ltorg
