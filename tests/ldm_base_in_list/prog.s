@ main(void) is not used: entry is _start.
@
@ Test (Member A): LDM write-back rules (handout "What people get wrong" 8).
@ LDM writes back only when the base register is NOT in the list; when it is,
@ the base ends up holding the loaded word. STM always writes back.
@ The base is tried as the lowest, a middle, the highest and the only register.
@ Each check prints one value with PUTHEX, one per line.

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
        ldr     r0, =0x20000000         @ five known words at 0x20000000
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

        @ 1. base is the lowest register in the list
        ldmia   r0, {r0, r1}            @ r0 = 11111111, r1 = 22222222
        svc     #0x13                   @ 11111111
        movs    r0, #10
        svc     #0x10
        movs    r0, r1
        svc     #0x13                   @ 22222222
        movs    r0, #10
        svc     #0x10

        @ 2. base in the middle of the list
        ldr     r2, =0x20000000
        ldmia   r2, {r1, r2, r3}        @ r1 = 11111111, r2 = 22222222, r3 = 33333333
        movs    r0, r2
        svc     #0x13                   @ 22222222 (not 2000000c)
        movs    r0, #10
        svc     #0x10
        movs    r0, r3
        svc     #0x13                   @ 33333333
        movs    r0, #10
        svc     #0x10

        @ 3. base is the highest register in the list
        ldr     r3, =0x20000004
        ldmia   r3, {r0, r1, r2, r3}    @ r0..r3 = 22222222 .. 55555555
        svc     #0x13                   @ 22222222
        movs    r0, #10
        svc     #0x10
        movs    r0, r3
        svc     #0x13                   @ 55555555
        movs    r0, #10
        svc     #0x10

        @ 4. base not in the list: written back
        ldr     r4, =0x20000000
        ldmia   r4!, {r0, r1, r2}       @ r4 = 2000000c
        movs    r0, r4
        svc     #0x13                   @ 2000000c
        movs    r0, #10
        svc     #0x10
        movs    r0, r2
        svc     #0x13                   @ 33333333
        movs    r0, #10
        svc     #0x10

        @ 5. base is the only register
        ldr     r5, =0x20000008
        ldmia   r5, {r5}                @ r5 = 33333333
        movs    r0, r5
        svc     #0x13                   @ 33333333
        movs    r0, #10
        svc     #0x10

        @ 6. STM always writes back, then LDM reads the words it stored
        ldr     r6, =0x20000020
        ldr     r1, =0xaaaaaaaa
        ldr     r2, =0xbbbbbbbb
        stmia   r6!, {r1, r2}           @ r6 = 20000028
        movs    r0, r6
        svc     #0x13                   @ 20000028
        movs    r0, #10
        svc     #0x10
        ldr     r7, =0x20000020
        ldmia   r7!, {r3, r4}           @ r3 = aaaaaaaa, r4 = bbbbbbbb, r7 = 20000028
        movs    r0, r4
        svc     #0x13                   @ bbbbbbbb
        movs    r0, #10
        svc     #0x10

        movs    r0, #0
        svc     #0x00                   @ EXIT 0
