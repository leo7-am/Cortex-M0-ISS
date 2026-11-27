@ main(void) is not used: entry is _start.
@
@ Test (Member A): stack overflow. With sp at the bottom of RAM, PUSH would
@ write to 0x1ffffffc, which is unmapped: FAULT BUS at the PUSH. The PUSH does
@ not retire, so it gets no trace line and sp keeps its old value.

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
        ldr     r0, =0x20000000         @ lowest RAM address
        mov     sp, r0
        movs    r1, #1
        push    {r1}                    @ FAULT BUS at pc=0x00000106
        movs    r0, #0
        svc     #0x00
