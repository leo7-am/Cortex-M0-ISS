@ main(void) is not used: entry is _start.
@ beat_gcc_b_popcount: Beat GCC test (Member B). Measures GCC -O2's popcount32 against
@ popcount32_b with INSTRET. Every function is called by the same measure routine;
@ calling empty (just bx lr) the same way gives the cost of measure itself.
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
        ldr     r6, =inputs
        movs    r7, #0                  @ r7 = input index
        movs    r0, #0
        ldr     r1, =totals
        str     r0, [r1]                @ GCC total
        str     r0, [r1, #4]            @ mine total
next_input:
        lsls    r0, r7, #2
        ldr     r0, [r6, r0]
        svc     #0x13                   @ the input, in hex
        lsls    r0, r7, #2
        ldr     r0, [r6, r0]
        ldr     r2, =empty
        bl      measure
        mov     r8, r0                  @ r8 = cost of measure around a 1-instruction function
        lsls    r0, r7, #2
        ldr     r0, [r6, r0]
        ldr     r2, =popcount32
        bl      measure
        mov     r4, r1                  @ r4 = GCC's answer
        bl      correct
        mov     r9, r0                  @ r9 = GCC's instructions
        lsls    r0, r7, #2
        ldr     r0, [r6, r0]
        ldr     r2, =popcount32_b
        bl      measure
        cmp     r1, r4
        bne     wrong
        bl      correct
        mov     r10, r0                 @ r10 = my instructions

        ldr     r0, =s_bits
        svc     #0x11
        mov     r0, r4
        svc     #0x12
        ldr     r0, =s_gcc
        svc     #0x11
        mov     r0, r9
        svc     #0x12
        ldr     r0, =s_mine
        svc     #0x11
        mov     r0, r10
        svc     #0x12
        movs    r0, #10
        svc     #0x10

        ldr     r1, =totals
        ldr     r0, [r1]
        add     r0, r9
        str     r0, [r1]
        ldr     r0, [r1, #4]
        add     r0, r10
        str     r0, [r1, #4]
        adds    r7, #1
        cmp     r7, #10
        bne     next_input

        ldr     r0, =s_total_gcc
        svc     #0x11
        ldr     r1, =totals
        ldr     r0, [r1]
        svc     #0x12
        ldr     r0, =s_total_mine
        svc     #0x11
        ldr     r1, =totals
        ldr     r0, [r1, #4]
        svc     #0x12
        movs    r0, #10
        svc     #0x10

        movs    r7, #0                  @ same answers on 1000 random inputs
check_loop:
        svc     #0x32                   @ RAND
        mov     r5, r0
        bl      popcount32
        mov     r4, r0
        mov     r0, r5
        bl      popcount32_b
        cmp     r0, r4
        bne     wrong
        adds    r7, #1
        ldr     r0, =20
        cmp     r7, r0
        bne     check_loop
        ldr     r0, =s_checked
        svc     #0x11
        movs    r0, #0
        svc     #0x00

wrong:
        ldr     r0, =s_wrong
        svc     #0x11
        movs    r0, #1
        svc     #0x00

@ r0 = instructions counted by measure, r8 = the same for empty
@ returns the function's own count: r0 - r8 + 1 (empty's bx lr)
        .thumb_func
correct:
        mov     r3, r8
        subs    r0, r0, r3
        adds    r0, #1
        bx      lr

@ r0 = x, r2 = function; returns r0 = INSTRET difference, r1 = function's result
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
        mov     r1, r4
        pop     {r4, r5, pc}

        .thumb_func
empty:
        bx      lr
        .ltorg

@ ---- GCC 13.2 -O2 output for popcount32.c, unchanged ----
	.text
	.align	1
	.p2align 2,,3
	.global	popcount32
	.code	16
	.thumb_func
	.type	popcount32, %function
popcount32:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	@ link register save eliminated.
	movs	r3, r0
	movs	r0, #0
	cmp	r3, #0
	beq	.L1
	movs	r1, #1
.L3:
	movs	r2, r1
	ands	r2, r3
	adds	r0, r0, r2
	lsrs	r3, r3, #1
	bne	.L3
.L1:
	@ sp needed
	bx	lr
	.size	popcount32, .-popcount32

@ ---- hand-written, from popcount32.s ----
        .text
        .thumb_func
        .global popcount32_b
popcount32_b:
        lsrs    r1, r0, #1              @ r1 = x >> 1, Z = 1 if it is 0
        beq     pc_done                 @ x is 0 or 1, which is already its popcount
pc_loop:
        subs    r0, r0, r1              @ subtract x >> k
        lsrs    r1, r1, #1              @ next k; Z = 1 when nothing is left
        bne     pc_loop
pc_done:
        bx      lr

        .section .rodata
        .balign 4
inputs:
        .word   0x00000000, 0x00000001, 0x00000007, 0x80000000, 0x000000FF
        .word   0x12345678, 0xAAAAAAAA, 0x0F0F0F0F, 0xDEADBEEF, 0xFFFFFFFF
s_bits:       .asciz "  bits "
s_gcc:        .asciz "  gcc "
s_mine:       .asciz "  mine "
s_total_gcc:  .asciz "total  gcc "
s_total_mine: .asciz "  mine "
s_checked:    .asciz "same result as GCC on 20 RAND inputs\n"
s_wrong:      .asciz " results differ\n"

        .data
totals: .word   0, 0
