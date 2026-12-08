# Beat GCC: popcount32 (Member C: Farah Habib)

```c
unsigned int popcount32(unsigned int x) {
    unsigned int count = 0;
    while (x != 0) {
        count += x & 1u;
        x >>= 1;
    }
    return count;
}
```

## The two versions

GCC 13.2.0 (`arm-none-eabi`, course C template flags:
`-mcpu=cortex-m0 -mthumb -O2 -ffreestanding -fno-builtin -fno-stack-protector -nostdlib`):

```
popcount32:
    movs  r3, r0
    movs  r0, #0
    cmp   r3, #0
    beq   end
    movs  r1, #1
loop:
    movs  r2, r1
    ands  r2, r3          @ x & 1
    adds  r0, r0, r2      @ count += x & 1
    lsrs  r3, r3, #1      @ x >>= 1
    bne   loop
end:
    bx    lr
```

Mine (`popcount32.s`):

```
popcount32:
    movs  r1, r0          @ r1 = x, Z = (x == 0)
    beq   2f
    movs  r0, #0
1:  adds  r0, #1          @ count++
    subs  r2, r1, #1
    ands  r1, r2          @ x &= x - 1 clears the lowest 1 bit
    bne   1b
2:  bx    lr
```

GCC's loop runs once per bit position up to the highest 1 bit (up to 32 times, 5
instructions each). Mine runs once per 1 bit (4 instructions each).

## Results

| | GCC -O2 | Mine |
|---|---|---|
| Size | 11 instructions, **22 bytes** | 8 instructions, **16 bytes** |
| Executed, x = 0 | 5 | 3 |
| Executed, x != 0 | 6 + 5 x (position of highest 1 bit + 1) | 4 + 4 x (number of 1 bits) |

Since the number of 1 bits is never more than the position of the highest 1 bit + 1,
mine executes fewer instructions for **every** input.

Measured on our simulator and on refiss v1.1 (same output on both):

| input | 1 bits | GCC | mine |
|---|---|---|---|
| 0x00000000 | 0 | 5 | 3 |
| 0x00000001 | 1 | 11 | 8 |
| 0x00000007 | 3 | 21 | 16 |
| 0x80000000 | 1 | 166 | 8 |
| 0x000000FF | 8 | 46 | 36 |
| 0x12345678 | 13 | 151 | 56 |
| 0xAAAAAAAA | 16 | 166 | 68 |
| 0x0F0F0F0F | 16 | 146 | 68 |
| 0xDEADBEEF | 24 | 166 | 100 |
| 0xFFFFFFFF | 32 | 166 | 132 |
| **total** | | **1044** | **495** |

Both versions return the same value for every input.

## How it is measured

`beat_gcc.c` is the course C template with both functions in one program: GCC compiles
`popcount32`, and my version is added as `popcount32_thumb` in a top-level `asm` block.
`measure()` reads INSTRET (`svc #0x30`) before and after one call through a function
pointer, so every function is called by exactly the same code. The cost of that
measuring code is found by measuring `nothing()`, which is only `bx lr` (1 instruction),
and subtracted from every result.

The counts were also checked a second way: counting the trace lines whose pc is inside
each function (GCC 0x23c-0x250, mine 0x214-0x222) gives the same totals, 1044 and 495.

Sizes come from the disassembly: GCC's `popcount32` is 0x23c-0x251 (22 bytes, followed by
a 2-byte `nop` for alignment), mine is 0x214-0x223 (16 bytes).

## Reproduce

```
make
./iss programs/beat_gcc/beat_gcc.dump
./iss --disasm programs/beat_gcc/beat_gcc.dump
```

Or paste `beat_gcc.c` into the course C template on Compiler Explorer, copy the readelf
output, and run it on refiss.
