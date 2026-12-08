@ Member A: HW3 problem 3 (division).
@ Reads a dividend and a divisor and prints the quotient and remainder.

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
        ldr     r0, =msg_dividend
        svc     #0x11
        svc     #0x15
        movs    r4, r0

        ldr     r0, =msg_divisor
        svc     #0x11
        svc     #0x15
        movs    r5, r0

        cmp     r4, #0
        blt     negative
        cmp     r5, #0
        blt     negative
        beq     zero

        movs    r0, r4
        movs    r1, r5
        bl      udiv
        movs    r4, r0
        movs    r5, r1

        ldr     r0, =msg_quotient
        svc     #0x11
        movs    r0, r4
        svc     #0x12
        ldr     r0, =msg_newline
        svc     #0x11

        ldr     r0, =msg_remainder
        svc     #0x11
        movs    r0, r5
        svc     #0x12
        ldr     r0, =msg_newline
        svc     #0x11
        b       exit

negative:
        ldr     r0, =msg_negative
        svc     #0x11
        b       exit

zero:
        ldr     r0, =msg_zero
        svc     #0x11

exit:
        movs    r0, #0
        svc     #0x00

@ udiv: r0 / r1 -> r0 = quotient, r1 = remainder
        .thumb_func
udiv:
        push    {r4, lr}
        movs    r2, #0
        movs    r3, #0
        movs    r4, #32
udiv_loop:
        lsls    r2, r2, #1
        lsls    r0, r0, #1              @ C = next dividend bit
        adcs    r3, r3                  @ remainder = remainder * 2 + C
        cmp     r3, r1
        bcc     udiv_next
        subs    r3, r3, r1
        adds    r2, #1
udiv_next:
        subs    r4, #1
        bne     udiv_loop
        movs    r0, r2
        movs    r1, r3
        pop     {r4, pc}

        .section .rodata
msg_dividend:   .asciz  "Enter the dividend: "
msg_divisor:    .asciz  "Enter the divisor: "
msg_negative:   .asciz  "Error: enter non-negative numbers only.\n"
msg_zero:       .asciz  "Error: the divisor cannot be 0.\n"
msg_quotient:   .asciz  "Quotient = "
msg_remainder:  .asciz  "Remainder = "
msg_newline:    .asciz  "\n"
