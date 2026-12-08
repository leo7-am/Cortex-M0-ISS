@ Member A test: push and pop all low registers with lr and pc.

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
        movs    r0, #0x10
        movs    r1, #0x11
        movs    r2, #0x12
        movs    r3, #0x13
        movs    r4, #0x14
        movs    r5, #0x15
        movs    r6, #0x16
        movs    r7, #0x17
        bl      func

        svc     #0x13
        movs    r0, #10
        svc     #0x10
        movs    r0, r1
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        movs    r0, r4
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        movs    r0, r7
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        mov     r0, sp
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        movs    r0, #0
        svc     #0x00

        .thumb_func
func:
        push    {r0, r1, r2, r3, r4, r5, r6, r7, lr}
        mov     r0, sp
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        ldr     r0, [sp, #0]
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        ldr     r0, [sp, #28]
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        ldr     r0, [sp, #32]
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        movs    r0, #0
        movs    r1, #0
        movs    r2, #0
        movs    r3, #0
        movs    r4, #0
        movs    r5, #0
        movs    r6, #0
        movs    r7, #0
        pop     {r0, r1, r2, r3, r4, r5, r6, r7, pc}
