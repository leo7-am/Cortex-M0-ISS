@ main(void) is not used: entry is _start.
@
@ cond_branches: every B<cond> after CMP of -1 with 1, 1 with -1, 7 with 7 and
@ 0x80000000 with 1 (signed overflow). Prints T or F for eq ne cs cc mi pl vs vc hi ls
@ ge lt gt le, one line per compare.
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
        movs    r6, #'F'
        movs    r7, #'T'
        ldr     r4, =0xFFFFFFFF         @ -1 signed, the largest unsigned
        movs    r5, #1
        bl      all_conds               @ compares r4 with r5
        movs    r4, #1
        ldr     r5, =0xFFFFFFFF
        bl      all_conds
        movs    r4, #7
        movs    r5, #7
        bl      all_conds
        ldr     r4, =0x80000000
        movs    r5, #1
        bl      all_conds               @ signed overflow: V = 1
        movs    r0, #0
        svc     #0x00

@ r4, r5: does cmp r4, r5 then tests eq ne cs cc mi pl vs vc hi ls ge lt gt le
        .thumb_func
all_conds:
        cmp     r4, r5
        mov     r0, r6
        bne     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        beq     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bcc     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bcs     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bpl     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bmi     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bvc     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bvs     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bls     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bhi     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        blt     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bge     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        ble     1f
        mov     r0, r7
1:      svc     #0x10
        mov     r0, r6
        bgt     1f
        mov     r0, r7
1:      svc     #0x10
        movs    r0, #10
        svc     #0x10
        bx      lr
        .ltorg
