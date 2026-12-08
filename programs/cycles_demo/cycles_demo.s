@ Member A: cycle counting demo.
@ Measures strlen with INSTRET and CYCLES.
@ Run with --cpu m0 and --cpu m0plus.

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
        svc     #0x30
        mov     r4, r0
        svc     #0x31
        mov     r5, r0

        ldr     r0, =text
        bl      strlen
        mov     r6, r0

        svc     #0x31
        subs    r5, r0, r5
        svc     #0x30
        subs    r4, r0, r4

        ldr     r0, =m_len
        svc     #0x11
        mov     r0, r6
        svc     #0x12
        ldr     r0, =m_instr
        svc     #0x11
        mov     r0, r4
        svc     #0x12
        ldr     r0, =m_cycles
        svc     #0x11
        mov     r0, r5
        svc     #0x12
        movs    r0, #10
        svc     #0x10

        movs    r0, #0
        svc     #0x00

        .thumb_func
strlen:
        movs    r1, r0
loop:
        ldrb    r2, [r0]
        adds    r0, #1
        cmp     r2, #0
        bne     loop
        subs    r0, r0, r1
        subs    r0, #1
        bx      lr

        .ltorg

        .section .rodata
text:     .asciz "Hello, Cortex-M0!"
m_len:    .asciz "length = "
m_instr:  .asciz "\ninstructions = "
m_cycles: .asciz "\ncycles = "
