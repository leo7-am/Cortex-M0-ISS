@ int fib(int n)
@ r0 = n, returns fib(n) = fib(n - 1) + fib(n - 2), with fib(0) = 0 and fib(1) = 1
        .syntax unified
        .cpu    cortex-m0
        .thumb
        .text
        .thumb_func
        .global fib
fib:
        cmp     r0, #2
        blt     fib_leaf                @ fib(0) = 0, fib(1) = 1: r0 is already the answer
        push    {r4, r5, lr}
        movs    r4, r0                  @ r4 = n
        subs    r0, #1
        bl      fib
        movs    r5, r0                  @ r5 = fib(n - 1)
        subs    r0, r4, #2
        bl      fib
        adds    r0, r0, r5
        pop     {r4, r5, pc}
fib_leaf:
        bx      lr
