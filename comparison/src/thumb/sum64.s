@ unsigned long long sum64(const unsigned long long *a, int n)
@ r0 = a, r1 = n, returns the sum in r1:r0 (high:low)
        .syntax unified
        .cpu    cortex-m0
        .thumb
        .text
        .thumb_func
        .global sum64
sum64:
        push    {r4, r5}
        movs    r2, #0                  @ r3:r2 = sum
        movs    r3, #0
        cmp     r1, #0
        beq     sum_done
sum_loop:
        ldmia   r0!, {r4, r5}           @ r5:r4 = a[i], and r0 moves to a[i + 1]
        adds    r2, r2, r4
        adcs    r3, r5                  @ high words plus the carry from the low words
        subs    r1, #1
        bne     sum_loop
sum_done:
        movs    r0, r2
        movs    r1, r3
        pop     {r4, r5}
        bx      lr
