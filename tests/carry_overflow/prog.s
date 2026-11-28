@ main(void) is not used: entry is _start.
@
@ carry_overflow: the carry and overflow corners. 0xffffffff + 1 gives 0 with Z = 1 and
@ C = 1; 0x7fffffff + 1 overflows (N = 1, V = 1); 0x80000000 - 1 overflows (C = 1, V = 1);
@ 3 - 5 borrows (C = 0); 5 - 5 is Z = 1, C = 1. show prints NZCV as four digits using only
@ MOV and branches, so printing never changes the flags it is printing.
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
        movs    r6, #'0'
        movs    r7, #'1'
        ldr     r0, =0xFFFFFFFF
        movs    r1, #1
        adds    r2, r0, r1              @ 0, Z=1 C=1
        bl      show
        ldr     r0, =0x7FFFFFFF
        adds    r2, r0, r1              @ signed overflow, N=1 V=1
        bl      show
        ldr     r0, =0x80000000
        subs    r2, r0, r1              @ signed overflow, C=1 V=1
        bl      show
        movs    r0, #3
        movs    r1, #5
        cmp     r0, r1                  @ borrow, so C=0, N=1
        bl      show
        movs    r1, #5
        cmp     r1, r1                  @ equal: Z=1 C=1
        bl      show
        movs    r0, #0
        svc     #0x00

@ prints NZCV as four digits; mov and svc leave the flags alone
        .thumb_func
show:   mov     r0, r6
        bpl     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bne     2f
        mov     r0, r7
2:      svc     #0x10
        mov     r0, r6
        bcc     3f
        mov     r0, r7
3:      svc     #0x10
        mov     r0, r6
        bvc     4f
        mov     r0, r7
4:      svc     #0x10
        movs    r0, #10
        svc     #0x10
        bx      lr
        .ltorg
