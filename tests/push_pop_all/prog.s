@ main(void) is not used: entry is _start.
@
@ Test (Member A): push {r0-r7, lr} and pop {r0-r7, pc} with every low register.
@ PUSH puts the lowest register at the lowest address, so r0 is at [sp, #0] and
@ lr at [sp, #32]. The function clobbers every register, and the POP must give
@ all of them back and return through pc.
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
        movs    r0, #0x10
        movs    r1, #0x11
        movs    r2, #0x12
        movs    r3, #0x13
        movs    r4, #0x14
        movs    r5, #0x15
        movs    r6, #0x16
        movs    r7, #0x17
        bl      func                    @ lr = return address | 1

        svc     #0x13                   @ r0 = 00000010 after the POP
        movs    r0, #10
        svc     #0x10
        movs    r0, r1
        svc     #0x13                   @ 00000011
        movs    r0, #10
        svc     #0x10
        movs    r0, r4
        svc     #0x13                   @ 00000014
        movs    r0, #10
        svc     #0x10
        movs    r0, r7
        svc     #0x13                   @ 00000017
        movs    r0, #10
        svc     #0x10
        mov     r0, sp
        svc     #0x13                   @ 20040000: sp back where it started
        movs    r0, #10
        svc     #0x10

        movs    r0, #0
        svc     #0x00                   @ EXIT 0

        .thumb_func
func:
        push    {r0, r1, r2, r3, r4, r5, r6, r7, lr}   @ sp = 2003ffdc
        mov     r0, sp
        svc     #0x13                   @ 2003ffdc: 9 words below the top
        movs    r0, #10
        svc     #0x10
        ldr     r0, [sp, #0]
        svc     #0x13                   @ 00000010: r0 at the lowest address
        movs    r0, #10
        svc     #0x10
        ldr     r0, [sp, #28]
        svc     #0x13                   @ 00000017: r7 just below lr
        movs    r0, #10
        svc     #0x10
        ldr     r0, [sp, #32]
        svc     #0x13                   @ lr, odd: the return address | 1
        movs    r0, #10
        svc     #0x10

        movs    r0, #0                  @ clobber every low register
        movs    r1, #0
        movs    r2, #0
        movs    r3, #0
        movs    r4, #0
        movs    r5, #0
        movs    r6, #0
        movs    r7, #0
        pop     {r0, r1, r2, r3, r4, r5, r6, r7, pc}   @ restore all and return
