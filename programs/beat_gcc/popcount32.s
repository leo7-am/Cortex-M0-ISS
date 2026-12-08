@ Beat GCC bonus (Member C: Farah Habib)
@ unsigned int popcount32(unsigned int x): number of 1 bits in x.
@ x & (x - 1) clears the lowest 1 bit, so the loop runs once per 1 bit
@ instead of once per bit position like GCC's version.
@ 8 instructions, 16 bytes. Executes 3 instructions for x = 0, else 4 + 4 * (number of 1 bits).
@ The same code is in beat_gcc.c (as popcount32_thumb), which measures it against GCC.

        .syntax unified
        .cpu    cortex-m0
        .thumb

        .text
        .thumb_func
        .global popcount32
popcount32:
        movs    r1, r0                  @ r1 = x, Z = (x == 0)
        beq     2f                      @ x == 0: r0 is already 0
        movs    r0, #0                  @ count = 0
1:      adds    r0, #1                  @ count++
        subs    r2, r1, #1
        ands    r1, r2                  @ x &= x - 1, Z = (x == 0)
        bne     1b
2:      bx      lr
