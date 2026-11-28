@ main(void) is not used: entry is _start.
@
@ fault_undefined: BKPT is a real M0 instruction but not in our subset, so it is an
@ UNDEFINED fault at the BKPT. The output before it is printed and flushed first.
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
        movs    r0, #'o'
        svc     #0x10
        movs    r0, #'k'
        svc     #0x10
        movs    r0, #10
        svc     #0x10
        bkpt    #0                      @ FAULT UNDEFINED here
        movs    r0, #0
        svc     #0x00
