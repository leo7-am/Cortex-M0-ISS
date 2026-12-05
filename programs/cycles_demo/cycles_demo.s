@ main(void) is not used: entry is _start.
@
@ Cycle counting extension (Member A: Marwan Aboelnour)
@ Measures one function, strlen, with INSTRET and CYCLES and prints the counts.
@ Run it once for each core and compare:
@   ./iss programs/cycles_demo/cycles_demo.dump
@   ./iss --cpu m0plus programs/cycles_demo/cycles_demo.dump
@
@ The two deltas also count the measuring code around the call, so subtract it:
@   instructions: 9 (both cores)
@   cycles:       9 on the M0, 8 on the M0+ (bl costs one cycle less)
@ CPI = corrected cycles / corrected instructions.

        .syntax unified
        .cpu    cortex-m0
        .thumb

        .section .vectors, "a"
        .word   0x20040000              @ initial sp: top of RAM
        .word   _start                  @ reset vector

        .text
        .thumb_func
        .global _start
_start:
        svc     #0x30                   @ INSTRET -> r0
        mov     r4, r0                  @ r4 = instructions before
        svc     #0x31                   @ CYCLES -> r0
        mov     r5, r0                  @ r5 = cycles before

        ldr     r0, =text
        bl      strlen                  @ the measured function: r0 = length
        mov     r6, r0                  @ r6 = length

        svc     #0x31                   @ CYCLES
        subs    r5, r0, r5              @ r5 = cycles used
        svc     #0x30                   @ INSTRET
        subs    r4, r0, r4              @ r4 = instructions used

        ldr     r0, =m_len
        svc     #0x11                   @ PUTS
        mov     r0, r6
        svc     #0x12                   @ PUTINT
        ldr     r0, =m_instr
        svc     #0x11
        mov     r0, r4
        svc     #0x12
        ldr     r0, =m_cycles
        svc     #0x11
        mov     r0, r5
        svc     #0x12
        movs    r0, #10
        svc     #0x10                   @ PUTCHAR '\n'

        movs    r0, #0
        svc     #0x00                   @ EXIT

@ strlen: r0 = address of a string, returns its length in r0
        .thumb_func
strlen:
        movs    r1, r0                  @ r1 = start of the string
loop:
        ldrb    r2, [r0]                @ next character
        adds    r0, #1
        cmp     r2, #0
        bne     loop                    @ until the NUL
        subs    r0, r0, r1              @ length + 1 (the NUL was counted)
        subs    r0, #1
        bx      lr

        .ltorg

        .section .rodata
text:     .asciz "Hello, Cortex-M0!"
m_len:    .asciz "length = "
m_instr:  .asciz "\ninstructions = "
m_cycles: .asciz "\ncycles = "
