@ Member A test: LDM with the base register in the list.
@ The base gets the loaded word and is not written back.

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
        ldr     r0, =0x20000000
        ldr     r1, =0x11111111
        str     r1, [r0, #0]
        ldr     r1, =0x22222222
        str     r1, [r0, #4]
        ldr     r1, =0x33333333
        str     r1, [r0, #8]
        ldr     r1, =0x44444444
        str     r1, [r0, #12]
        ldr     r1, =0x55555555
        str     r1, [r0, #16]

        ldmia   r0, {r0, r1}
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        movs    r0, r1
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        ldr     r2, =0x20000000
        ldmia   r2, {r1, r2, r3}
        movs    r0, r2
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        movs    r0, r3
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        ldr     r3, =0x20000004
        ldmia   r3, {r0, r1, r2, r3}
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        movs    r0, r3
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        ldr     r4, =0x20000000
        ldmia   r4!, {r0, r1, r2}       @ base not in the list: written back
        movs    r0, r4
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        movs    r0, r2
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        ldr     r5, =0x20000008
        ldmia   r5, {r5}
        movs    r0, r5
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        ldr     r6, =0x20000020
        ldr     r1, =0xaaaaaaaa
        ldr     r2, =0xbbbbbbbb
        stmia   r6!, {r1, r2}
        movs    r0, r6
        svc     #0x13
        movs    r0, #10
        svc     #0x10
        ldr     r7, =0x20000020
        ldmia   r7!, {r3, r4}
        movs    r0, r4
        svc     #0x13
        movs    r0, #10
        svc     #0x10

        movs    r0, #0
        svc     #0x00
