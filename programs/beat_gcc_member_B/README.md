# Beat GCC: popcount32 (Member B: Adham Abotarboush)

## The idea

GCC's loop looks at one bit position per iteration (5 instructions each). Mine uses

    popcount(x) = x - (x >> 1) - (x >> 2) - ... - (x >> 31)

A 1 bit at position i adds 2^i to x, and 2^(i-1) + 2^(i-2) + ... + 1 = 2^i - 1 to the terms
being subtracted, so each 1 bit leaves exactly 1 and 0 bits leave nothing. The loop subtracts
`x >> 1`, `x >> 2`, ... and stops as soon as the shifted value is 0, so it is 3 instructions
per bit position and needs no counter: `lsrs` sets Z for the `bne`.

```
popcount32_b:
        lsrs    r1, r0, #1      @ r1 = x >> 1, Z = 1 if it is 0
        beq     pc_done         @ x is 0 or 1, which is already its popcount
pc_loop:
        subs    r0, r0, r1      @ subtract x >> k
        lsrs    r1, r1, #1      @ next k; Z = 1 when nothing is left
        bne     pc_loop
pc_done:
        bx      lr
```

## Results

| | GCC -O2 | Mine |
|---|---|---|
| Size (`.text`, `readelf -SW`) | **24 bytes** (11 instructions + 2-byte padding) | **12 bytes** (6 instructions) |
| Executed, x = 0 | 5 | 3 |
| Executed, x = 1 | 11 | 3 |
| Executed, x >= 2 | 6 + 5 x L | 3 x L |

L is the bit length of x (position of the highest 1 bit + 1). Since 3L < 6 + 5L, mine executes
fewer instructions than GCC's for every input, and it is half the size.

Measured on our simulator and on refiss v1.1 (identical output):

| Input | 1 bits | GCC | Mine |
|---|---:|---:|---:|
| 0x00000000 | 0 | 5 | 3 |
| 0x00000001 | 1 | 11 | 3 |
| 0x00000007 | 3 | 21 | 9 |
| 0x80000000 | 1 | 166 | 96 |
| 0x000000FF | 8 | 46 | 24 |
| 0x12345678 | 13 | 151 | 87 |
| 0xAAAAAAAA | 16 | 166 | 96 |
| 0x0F0F0F0F | 16 | 146 | 84 |
| 0xDEADBEEF | 24 | 166 | 96 |
| 0xFFFFFFFF | 32 | 166 | 96 |
| **Total** | | **1044** | **594** |

The program also checks that both functions give the same answer for 1000 RAND inputs.

## How it is measured

`measure_popcount.s` is built with the course assembly template. It contains GCC's `-O2`
output for `popcount32.c` unchanged (only file-level directives removed) and my function from
`popcount32.s`. A `measure` routine reads INSTRET (`svc #0x30`), calls the function through
`blx`, and reads INSTRET again. Every function, including `empty` (just `bx lr`), is called
through the same routine, so

    function = INSTRET difference(function) - INSTRET difference(empty) + 1

counts from the function's first instruction through its `bx lr`. The same totals come out of
the trace: counting the trace lines whose pc is inside each function gives 1044 and 594.

Sizes come from function-only objects, the way the comparison study measures them:

    arm-none-eabi-gcc -mcpu=cortex-m0 -mthumb -O2 -ffreestanding -fno-builtin -c popcount32.c -o gcc.o
    arm-none-eabi-gcc -x assembler -mcpu=cortex-m0 -mthumb -c popcount32.s -o mine.o
    arm-none-eabi-readelf -SW gcc.o mine.o

Compiler: arm-none-eabi-gcc 13.2.1, the same version as the course templates.

## Reproduce

    make
    ./iss programs/beat_gcc_member_B/measure_popcount.dump

Or paste `measure_popcount.dump` into refiss. To rebuild the dump, paste `measure_popcount.s`
into the course assembly template, or run the kit's `tools/build_dump.py` on it.

## Compared with the x & (x - 1) version

Members A and C clear the lowest 1 bit each iteration, so their loop runs once per 1 bit
(4 + 4 x number of 1 bits). On these ten inputs that is 495 instructions against my 594: mine
loses when there are few 1 bits but a high one (0x80000000: 8 against 96). Mine is smaller,
12 bytes against their 16, and both beat GCC on every input.
