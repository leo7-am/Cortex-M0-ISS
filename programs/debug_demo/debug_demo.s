@ main(void) is not used: entry is _start.
@
@ Debugging aids extension (Member C: Farah Habib)
@ Fills an array of 10 words with RAND, dumps it with DUMP_MEM, sorts it with
@ insertion sort while only the sort is traced (TRACE_ON / TRACE_OFF), then dumps
@ and prints it again.
@ Run: ./iss --trace sort.trace programs/debug_demo/debug_demo.dump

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
        svc     #0x43                   @ TRACE_OFF: don't trace the set-up
        ldr     r6, =array              @ r6 = array
        movs    r7, #0                  @ r7 = byte offset

fill:
        svc     #0x32                   @ RAND -> r0
        lsrs    r0, r0, #22             @ keep 10 bits: 0 to 1023
        str     r0, [r6, r7]
        adds    r7, #4
        cmp     r7, #40
        bne     fill

        ldr     r0, =m_before
        svc     #0x11                   @ PUTS
        bl      print_array
        mov     r0, r6
        movs    r1, #40
        svc     #0x41                   @ DUMP_MEM (stderr)

        svc     #0x42                   @ TRACE_ON: trace only the sort
        movs    r4, #1                  @ i = 1
outer:
        cmp     r4, #10
        beq     sorted
        lsls    r0, r4, #2
        ldr     r1, [r6, r0]            @ key = a[i]
        subs    r5, r4, #1              @ j = i - 1
inner:
        cmp     r5, #0
        blt     insert
        lsls    r0, r5, #2
        ldr     r2, [r6, r0]            @ a[j]
        cmp     r2, r1
        bls     insert                  @ stop when a[j] <= key
        adds    r0, #4
        str     r2, [r6, r0]            @ a[j + 1] = a[j]
        subs    r5, #1
        b       inner
insert:
        adds    r5, #1
        lsls    r0, r5, #2
        str     r1, [r6, r0]            @ a[j + 1] = key
        adds    r4, #1
        b       outer
sorted:
        svc     #0x43                   @ TRACE_OFF: sort done

        ldr     r0, =m_after
        svc     #0x11
        bl      print_array
        mov     r0, r6
        movs    r1, #40
        svc     #0x41                   @ DUMP_MEM (stderr)

        movs    r0, #0
        svc     #0x00                   @ EXIT

@ print the 10 words of the array, separated by spaces, then a newline
        .thumb_func
print_array:
        movs    r7, #0
1:      ldr     r0, [r6, r7]
        svc     #0x12                   @ PUTINT
        movs    r0, #32
        svc     #0x10                   @ PUTCHAR ' '
        adds    r7, #4
        cmp     r7, #40
        bne     1b
        movs    r0, #10
        svc     #0x10                   @ PUTCHAR '\n'
        bx      lr

        .ltorg

        .section .rodata
m_before: .asciz "before: "
m_after:  .asciz "after:  "

        .data
        .balign 4
array:  .space  40
