# int fib(int n)
# a0 = n, returns fib(n) = fib(n - 1) + fib(n - 2), with fib(0) = 0 and fib(1) = 1
        .text
        .globl  fib
fib:
        li      t0, 2
        blt     a0, t0, fib_leaf        # fib(0) = 0, fib(1) = 1: a0 is already the answer
        addi    sp, sp, -16
        sw      ra, 12(sp)
        sw      s0, 8(sp)
        sw      s1, 4(sp)
        mv      s0, a0                  # s0 = n
        addi    a0, a0, -1
        jal     fib
        mv      s1, a0                  # s1 = fib(n - 1)
        addi    a0, s0, -2
        jal     fib
        add     a0, a0, s1
        lw      ra, 12(sp)
        lw      s0, 8(sp)
        lw      s1, 4(sp)
        addi    sp, sp, 16
fib_leaf:
        ret
