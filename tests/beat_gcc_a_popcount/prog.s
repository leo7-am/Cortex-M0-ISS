@ Beat GCC bonus (Member A: Marwan Aboelnour)
@ x & (x - 1) removes one 1 bit, so the loop runs once per 1 bit

        .syntax unified
        .cpu    cortex-m0
        .thumb

        .section .vectors, "a"
        .word   0x20040000
        .word   _start

        .text
        .thumb_func
        .global popcount32
popcount32:
        movs    r3, r0
        beq     done
        movs    r0, #0
loop:
        subs    r2, r3, #1
        adds    r0, #1
        ands    r3, r2
        bne     loop
done:
        bx      lr

@ GCC -O2 version
        .thumb_func
gcc_popcount32:
        movs    r3, r0
        movs    r0, #0
        cmp     r3, #0
        beq     gcc_end
        movs    r1, #1
gcc_loop:
        movs    r2, r1
        ands    r2, r3
        adds    r0, r0, r2
        lsrs    r3, r3, #1
        bne     gcc_loop
gcc_end:
        bx      lr

@ r0 = x, r2 = function -> r0 = instructions run, r1 = result
        .thumb_func
measure:
        push    {r4, r5, lr}
        mov     r4, r0
        svc     #0x30
        mov     r5, r0
        mov     r0, r4
        blx     r2
        mov     r4, r0
        svc     #0x30
        subs    r0, r0, r5
        subs    r0, #5
        mov     r1, r4
        pop     {r4, r5, pc}

        .thumb_func
        .global _start
_start:
        ldr     r6, =inputs
        ldr     r7, =inputs_end
next:
        ldr     r0, [r6]
        svc     #0x13
        ldr     r0, [r6]
        ldr     r2, =gcc_popcount32
        bl      measure
        mov     r4, r0
        mov     r5, r1
        ldr     r0, [r6]
        ldr     r2, =popcount32
        bl      measure
        cmp     r1, r5
        bne     wrong
        mov     r5, r0
        ldr     r0, =s_bits
        svc     #0x11
        mov     r0, r1
        svc     #0x12
        ldr     r0, =s_gcc
        svc     #0x11
        mov     r0, r4
        svc     #0x12
        ldr     r0, =s_mine
        svc     #0x11
        mov     r0, r5
        svc     #0x12
        movs    r0, #10
        svc     #0x10
        adds    r6, #4
        cmp     r6, r7
        bne     next
        movs    r0, #0
        svc     #0x00
wrong:
        ldr     r0, =s_wrong
        svc     #0x11
        movs    r0, #1
        svc     #0x00

        .ltorg

        .section .rodata
        .balign 4
inputs:
        .word   0x00000000, 0x00000001, 0x00000007, 0x80000000, 0x000000FF
        .word   0x12345678, 0xAAAAAAAA, 0x0F0F0F0F, 0xDEADBEEF, 0xFFFFFFFF
inputs_end:
s_bits:   .asciz "  bits "
s_gcc:    .asciz "  gcc "
s_mine:   .asciz "  mine "
s_wrong:  .asciz " results differ\n"
