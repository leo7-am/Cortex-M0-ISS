@ Member A test: loads, stores, LDM/STM and PUSH/POP.
@ Prints each loaded value with PUTHEX.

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
        ldr     r1, =0x20000100
        ldr     r2, =0x12345678
        str     r2, [r1, #4]
        ldr     r0, [r1, #4]
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        movs    r3, #4
        ldr     r0, [r1, r3]
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        strb    r2, [r1, #1]
        ldrb    r0, [r1, #1]
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        strh    r2, [r1, #2]
        ldrh    r0, [r1, #2]
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        movs    r3, #8
        ldr     r2, =0xffff8081
        str     r2, [r1, r3]
        ldrsb   r0, [r1, r3]
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        ldrsh   r0, [r1, r3]
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        ldrh    r0, [r1, r3]
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        ldrb    r0, [r1, r3]
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        movs    r3, #12
        movs    r4, #0xab
        strb    r4, [r1, r3]
        movs    r3, #14
        ldr     r4, =0xcdef
        strh    r4, [r1, r3]
        ldr     r0, [r1, #12]
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        movs    r0, #7
        ldr     r2, =0x22222222
        push    {r0, r1, r2, lr}
        ldr     r0, [sp, #8]
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        movs    r5, #0x55
        str     r5, [sp, #0]
        pop     {r0, r1, r2, r3}
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        str     r3, [r1, #16]
        ldr     r0, [r1, #16]
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        ldr     r2, =0x11111111
        ldr     r4, =0x44444444
        ldr     r6, =0x66666666
        stmia   r1!, {r2, r4, r6}
        ldr     r0, =0x20000100
        ldmia   r0!, {r2, r3, r4}
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        ldr     r0, =0x20000100
        ldmia   r0, {r0, r1}
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        ldr     r0, =done
        push    {r0}
        pop     {pc}                    @ branches to done
        movs    r0, #1
        svc     #0x00

        .thumb_func
done:
        movs    r0, #0
        svc     #0x00
