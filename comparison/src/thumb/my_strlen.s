@ size_t my_strlen(const char *s)
@ r0 = s, returns the number of bytes before the NUL
        .syntax unified
        .cpu    cortex-m0
        .thumb
        .text
        .thumb_func
        .global my_strlen
my_strlen:
        movs    r1, r0
strlen_loop:
        ldrb    r2, [r1]
        adds    r1, #1
        cmp     r2, #0                  @ ldrb does not set the flags
        bne     strlen_loop
        subs    r0, r1, r0
        subs    r0, #1                  @ r1 went one past the NUL
        bx      lr
