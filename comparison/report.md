# Comparing Thumb with RV32I

Four programs, each written by hand in Thumb and in RV32I and once in C, compiled for both with
GCC 13.2 at `-O2 -ffreestanding -fno-builtin`. Everything here is reproduced by
`comparison/measure.py` (see the end).

## Input data (the same bytes in every version)

| Program | Input |
|---|---|
| `my_strlen` | `"The quick brown fox jumps over the lazy dog"` (43 bytes + NUL) |
| `bubble_sort` | 20 words: 37, -5, 12, 99, 0, 64, -42, 7, 23, 81, 15, -1, 56, 3, 70, 28, -17, 45, 9, 31 |
| `fib` | recursive `fib(15)` = 610 |
| `sum64` | 16 unsigned 64-bit values: 0x00000000FFFFFFFF, 0x00000001FFFFFFFF, 0x0000000080000000, 0x00000000C0000000, 0x0123456789ABCDEF, 0x00000000FFFFFFF0, 0x0000000000000010, 0x00000010F0F0F0F0, 0x0000000000000001, 0x00000000FFFFFFFF, 0x0000ABCD12345678, 0x00000000DEADBEEF, 0x0000000100000000, 0x00000000FEDCBA98, 0x0000000000000000, 0x000000007FFFFFFF (sum 0x0123F14F2A5B8EDB) |

## Results

| Program | Version | Thumb bytes | RV32I bytes | Thumb instr | RV32I instr | M0 cycles | M0 CPI | M0+ cycles | M0+ CPI |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| my_strlen | hand | 16 | 28 | 180 | 136 | 312 | 1.73 | 268 | 1.49 |
| my_strlen | C -O2 | 24 | 40 | 178 | 134 | 308 | 1.73 | 265 | 1.49 |
| bubble_sort | hand | 36 | 60 | 1595 | 1403 | 2739 | 1.72 | 2451 | 1.54 |
| bubble_sort | C -O2 | 40 | 60 | 1597 | 1196 | 2741 | 1.72 | 2453 | 1.54 |
| fib | hand | 28 | 72 | 13807 | 20709 | 31559 | 2.29 | 26627 | 1.93 |
| fib | C -O2 | 596 | 1152 | 17667 | 15792 | 26168 | 1.48 | 24528 | 1.39 |
| sum64 | hand | 28 | 60 | 89 | 150 | 157 | 1.76 | 141 | 1.58 |
| sum64 | C -O2 | 36 | 76 | 89 | 151 | 159 | 1.79 | 143 | 1.61 |

Bytes are the `.text` size of an object holding only that function (`readelf -SW`). Instructions
are counted from the function's first instruction through its return, nested calls included.
Cycles use the course model; CPI = cycles / instructions. RV32I has no cycle model, so only
its sizes and instruction counts are given.

## The three largest differences

### 1. Saving registers: one PUSH against a run of `sw` (fib, 13807 vs 20709 instructions)

The biggest gap in the table is the hand-written `fib`: RV32I runs 50% more instructions and its
code is 2.6 times bigger (72 vs 28 bytes). Every call that recurses has to save the return
address and two values that live across the two calls:

| Thumb (11 instructions per inner call) | RV32I (18 instructions per inner call) |
|---|---|
| `cmp r0, #2` | `li t0, 2` |
| `blt fib_leaf` | `blt a0, t0, fib_leaf` |
| `push {r4, r5, lr}` | `addi sp, sp, -16` |
| | `sw ra, 12(sp)` |
| | `sw s0, 8(sp)` |
| | `sw s1, 4(sp)` |
| `movs r4, r0` ... `bl fib` ... `adds r0, r0, r5` | `mv s0, a0` ... `jal fib` ... `add a0, a0, s1` |
| `pop {r4, r5, pc}` | `lw ra, 12(sp)` |
| | `lw s0, 8(sp)` |
| | `lw s1, 4(sp)` |
| | `addi sp, sp, 16` |
| | `ret` |

PUSH moves `sp` and stores all three registers in one instruction, and POP restores them and
returns, because `pc` can be in the list. RV32I needs one `sw`/`lw` per register plus the two
`addi` on `sp` and a separate `ret`. With 986 inner calls that is 986 x 7 = 6902 extra
instructions, which is exactly the whole difference (20709 - 13807): the 987 leaf calls cost 3
instructions on both. The compare costs the same on both too: `blt` cannot take a constant, so
RV32I loads 2 into `t0` first, where Thumb's `cmp r0, #2` has it inside the instruction.

The cost of PUSH and POP shows up in the CPI instead: they are one instruction but one cycle per
register, so the hand `fib` has the highest CPI in the table (2.29 on the M0). The work is the
same memory traffic, just packed into fewer instructions. The M0+ CPI is lower (1.93) only
because its taken-branch penalty is 1 instead of 2, and `fib` is almost all calls and returns.

### 2. Flags for 64-bit addition (sum64, 89 vs 150 instructions)

| Thumb loop (5 instructions per value) | RV32I loop (9 instructions per value) |
|---|---|
| `ldmia r0!, {r4, r5}` | `lw t2, 0(a0)` |
| | `lw t3, 4(a0)` |
| `adds r2, r2, r4` | `add t0, t0, t2` |
| | `sltu t4, t0, t2` |
| `adcs r3, r5` | `add t1, t1, t3` |
| | `add t1, t1, t4` |
| | `addi a0, a0, 8` |
| `subs r1, #1` | `addi a1, a1, -1` |
| `bne sum_loop` | `bnez a1, sum_loop` |

Two Thumb features add up here. ADDS leaves the carry out of the low word in C, and ADCS adds it
into the high word, so a 64-bit add is two instructions. RV32I has no flags, so it rebuilds the
carry with `sltu` (the sum is smaller than an operand only if it wrapped) and adds it with a
third `add`. Then `ldmia r0!` loads both halves and moves the pointer in one instruction, where
RV32I needs two `lw` and an `addi`. Over 16 values that is 64 extra instructions in the loop
(61 overall, since RV32I needs no `push`/`pop` around it), and the RV32I function is more than
twice the size (60 vs 28 bytes). GCC finds the same ADDS/ADCS/LDMIA loop
for the C version, so the gap stays the same there (89 vs 151).

### 3. Compare-and-branch (my_strlen and bubble_sort, where RV32I wins on instructions)

In the other two programs RV32I runs fewer instructions: 136 vs 180 for `my_strlen` and 1196
vs 1597 for the C `bubble_sort`. The reason is the opposite of difference 2: a flags machine
needs a separate compare before most branches.

| Thumb strlen loop (4 per byte) | RV32I strlen loop (3 per byte) |
|---|---|
| `ldrb r2, [r1]` | `lbu t1, 0(t0)` |
| `adds r1, #1` | `addi t0, t0, 1` |
| `cmp r2, #0` | |
| `bne strlen_loop` | `bnez t1, strlen_loop` |

`ldrb` does not set the flags, so Thumb needs `cmp r2, #0` before `bne`, once per byte. RV32I's
`bnez t1` compares and branches in one instruction (it is `bne t1, x0`, using the zero
register). Bubble sort is the same story twice: `cmp r4, r5; ble` against `ble t2, t3` for every
pair, and in GCC's version `cmp r3, r4; bne` against `bne a5, a4` at the end of every inner loop.
That is why GCC's RV32I bubble sort (1196) beats ours (1403): it ends each pass by comparing two
pointers directly, which costs Thumb an extra `cmp` but RV32I nothing.

Even when Thumb runs more instructions its code is still smaller: `my_strlen` is 16 bytes
against 28, and `bubble_sort` 36 against 60, because every instruction here is 2 bytes instead
of 4. Across all eight versions Thumb's code is 39% to 67% the size of RV32I's.

### A note on the C fib

GCC at `-O2` inlines the recursion into itself several levels deep, giving 596 bytes of Thumb
and 1152 bytes of RV32I, 16 to 21 times the hand-written size. Fewer real calls means the
save/restore cost from difference 1 is paid less often, so on RV32I it runs 24% fewer
instructions than our hand version (15792 vs 20709). On Thumb it runs *more* than ours (17667 vs
13807): one PUSH already made our calls cheap, and the inlined code needs more live values than
r0-r7 can hold, so it moves them to and from the high registers (49 `mov`s with r8-r12 in the
function).

## How it was measured

**Code size.** Each function is alone in its own source (`comparison/src/thumb`, `src/rv32i`,
`src/c`). Hand-written files are assembled with `-x assembler`, the C files compiled with
`-mcpu=cortex-m0 -mthumb` or `-march=rv32i -mabi=ilp32` plus `-O2 -ffreestanding -fno-builtin`,
and the size is the `.text` line of `readelf -SW`. Compilers: arm-none-eabi-gcc 13.2.1 and
riscv64-unknown-elf-gcc 13.2.0.

**Thumb instructions and cycles.** Each function is put in a harness built with the course
assembly template (`comparison/harness/thumb`). The C versions use GCC's own `-S` output, with
only file-level directives removed; the script checks that the executed instructions are the
same as in the measured object. The harness reads INSTRET (`svc #0x30`) before and after the
call, then does exactly the same with CYCLES (`svc #0x31`). To remove the measuring code, every
measurement is repeated with the call going to `empty`, which is only `bx lr`, and

    function = delta(function) - delta(empty) + cost(bx lr)

where `bx lr` costs 1 instruction, 3 cycles on the M0 and 2 on the M0+. The overhead removed
this way is:

| Harness | Instructions | M0 cycles | M0+ cycles |
|---|---:|---:|---:|
| my_strlen (`mov`, `ldr`, `bl`, `mov`, `mov`, `svc`) | 6 | 10 | 9 |
| bubble_sort, sum64 (one more `movs` for n) | 7 | 11 | 10 |
| fib (`movs` instead of `ldr`) | 6 | 9 | 8 |

As a second check, the script counts the trace lines whose pc is inside the function; it gives
the same instruction counts as INSTRET for all eight versions. All harnesses print the same
output, counts and cycles on our simulator and on refiss v1.1.

**RV32I instructions.** Each version runs in a RARS 1.6 harness (`comparison/harness/rars`)
with the same data. RARS counts every instruction it executes (`ic` option), so each harness is
run twice, once calling the function and once calling `empty` (just `ret`), and

    function = count(with function) - count(with empty) + 1

The harness code around the call is identical in both files, so only the function remains.
GCC's RV32I output is pasted in with its directives removed and its `.L` labels renamed for
RARS; no instruction is changed. Every version's result is checked against the expected answer.

**Reproduce.**

    make
    python3 comparison/measure.py --rars path/to/rars1_6.jar --kit path/to/csce2303-m0-iss-student-v1.1

It rebuilds every object and harness, runs them, checks the results and writes
`comparison/results.md`. To just see one measurement: `./iss --cpu m0 comparison/harness/thumb/fib_hand.dump`.
