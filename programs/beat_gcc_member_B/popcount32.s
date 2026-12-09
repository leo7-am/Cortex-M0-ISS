@ unsigned int popcount32(unsigned int x), hand-written (Member B: Adham Abotarboush)
@ Uses popcount(x) = x - (x >> 1) - (x >> 2) - ... - (x >> 31).
@ A 1 bit at position i adds 2^i to x and 2^(i-1) + ... + 1 = 2^i - 1 to what is
@ subtracted, so every 1 bit leaves exactly 1. The loop stops once x >> k is 0.
@ 6 instructions, 12 bytes. Executes 3 instructions if x < 2, else 3 * (bit length of x).
        .syntax unified
        .cpu    cortex-m0
        .thumb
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
