# unsigned long long sum64(const unsigned long long *a, int n)
# a0 = a, a1 = n, returns the sum in a1:a0 (high:low)
        .text
        .globl  sum64
sum64:
        li      t0, 0                   # t1:t0 = sum
        li      t1, 0
        beqz    a1, sum_done
sum_loop:
        lw      t2, 0(a0)
        lw      t3, 4(a0)
        add     t0, t0, t2
        sltu    t4, t0, t2              # carry out of the low word: 1 if the sum wrapped
        add     t1, t1, t3
        add     t1, t1, t4
        addi    a0, a0, 8
        addi    a1, a1, -1
        bnez    a1, sum_loop
sum_done:
        mv      a0, t0
        mv      a1, t1
        ret
