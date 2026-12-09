@ void bubble_sort(int *a, int n)
@ r0 = a, r1 = n; sorts n signed words in place, smallest first
        .syntax unified
        .cpu    cortex-m0
        .thumb
        .text
        .thumb_func
        .global bubble_sort
bubble_sort:
        push    {r4, r5}
        subs    r1, #1                  @ r1 = pairs to compare in this pass
        ble     bs_done
bs_pass:
        movs    r2, r0                  @ r2 = &a[j]
        movs    r3, r1                  @ r3 = pairs left in this pass
bs_pair:
        ldr     r4, [r2]
        ldr     r5, [r2, #4]
        cmp     r4, r5
        ble     bs_next
        str     r5, [r2]
        str     r4, [r2, #4]
bs_next:
        adds    r2, #4
        subs    r3, #1
        bne     bs_pair
        subs    r1, #1                  @ the largest is now at the end
        bne     bs_pass
bs_done:
        pop     {r4, r5}
        bx      lr
