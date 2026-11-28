@ main(void) is not used: entry is _start.
@
@ blx_fnptr: calls through a function pointer with BLX, then MOV pc as a plain
@ branch (bit 0 ignored), then BLX lr, where the target must be read before lr is
@ overwritten with the return address.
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
        ldr     r4, =double
        movs    r0, #21
        blx     r4                      @ call through a pointer
        svc     #0x12
        movs    r0, #10
        svc     #0x10
        ldr     r4, =square
        movs    r0, #9
        blx     r4
        svc     #0x12
        movs    r0, #10
        svc     #0x10
        adr     r1, skip
        adds    r1, #1
        mov     pc, r1                  @ plain branch, bit 0 ignored
        movs    r0, #99                 @ skipped
        svc     #0x12
        .align  2
skip:   ldr     r0, =back
        mov     lr, r0
        blx     lr                      @ target read before lr is overwritten
        movs    r0, #1
        svc     #0x00

        .thumb_func
double: adds    r0, r0, r0
        bx      lr

        .thumb_func
square: muls    r0, r0, r0
        bx      lr

        .thumb_func
back:   movs    r0, #'o'
        svc     #0x10
        movs    r0, #'k'
        svc     #0x10
        movs    r0, #10
        svc     #0x10
        movs    r0, #0
        svc     #0x00
        .ltorg
