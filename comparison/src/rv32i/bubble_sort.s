# void bubble_sort(int *a, int n)
# a0 = a, a1 = n; sorts n signed words in place, smallest first
        .text
        .globl  bubble_sort
bubble_sort:
        addi    a1, a1, -1              # a1 = pairs to compare in this pass
        blez    a1, bs_done
bs_pass:
        mv      t0, a0                  # t0 = &a[j]
        mv      t1, a1                  # t1 = pairs left in this pass
bs_pair:
        lw      t2, 0(t0)
        lw      t3, 4(t0)
        ble     t2, t3, bs_next
        sw      t3, 0(t0)
        sw      t2, 4(t0)
bs_next:
        addi    t0, t0, 4
        addi    t1, t1, -1
        bnez    t1, bs_pair
        addi    a1, a1, -1              # the largest is now at the end
        bnez    a1, bs_pass
bs_done:
        ret
