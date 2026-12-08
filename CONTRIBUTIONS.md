# Contributions

## CP1

### Member A: Marwan Aboelnour
- Wrote the decoder (`decoder.hpp`, `decoder.cpp`). It reads all 43 instructions.
- Wrote `--disasm`, which prints the program's instructions like objdump does.
- Added to `iss.cpp`: finding the code section and reading the command line.
- Wrote the Thumb program `programs/divide/divide.s` (HW3 problem 3: division) and its dump.

### Member B: Adham Abotarboush
- Wrote the Thumb program `programs/range/range.s` (HW3 problem 1: count and sum of a range
  with a step) and its dump.

### Member C: Farah Habib
- Wrote the Thumb program `programs/fib/fib.s` (HW3 problem 5(a): recursive Fibonacci) and its
  dump. It keeps the RARS version's prompts and output, and `fib` is recursive with a
  12-byte stack frame (`push {r4, r5, lr}` / `pop {r4, r5, pc}`).

## CP2

### Member A: Marwan Aboelnour
- Wrote the load and store instructions in `execute.cpp`: `LDR`, `STR`, `LDRB`, `STRB`,
  `LDRH`, `STRH`, `LDRSB`, `LDRSH`, in all their forms (`[rn, #imm]`, `[rn, rm]`,
  `[sp, #imm]` and `[pc, #imm]`).
- Wrote `LDM`, `STM`, `PUSH` and `POP`. `POP {pc}` returns from a function and checks bit 0.
- Wrote the test program `tests/memory_ops`, which checks all of these against refiss.

### Member B: Adham Abotarboush
- Wrote the arithmetic, logic, shift and branch instructions in `src/alu.cpp` and
  `src/alu.hpp`; `execute.cpp` passes every instruction it doesn't handle to `execute_alu()`:
  - moves: `MOVS`, `MOV` (any registers), `MVNS`, `NOP`
  - arithmetic: `ADDS`, `SUBS`, `ADCS`, `SBCS`, `NEGS`, `MULS`, `ADD` (high registers),
    `ADD`/`SUB` with sp, `ADR`
  - logic and compare: `ANDS`, `ORRS`, `EORS`, `BICS`, `TST`, `CMP`, `CMN`
  - shifts: `LSLS`, `LSRS`, `ASRS` by immediate and by register, `RORS`, with the exact
    carry rules for amounts of 0 and 32 and above
  - extend and reverse: `SXTB`, `SXTH`, `UXTB`, `UXTH`, `REV`
  - branches: all `B<cond>`, `BL`, `BX`, `BLX`, and `MOV`/`ADD` with pc as a plain branch
- `add_with_carry()` sets N, Z, C and V for every add, subtract and compare, so C is
  "no borrow" on subtraction.
- `BX`/`BLX` check bit 0 before changing lr, so an INVSTATE fault leaves no change.

### Member C: Farah Habib
- Split the simulator into files: `machine.hpp/.cpp` (my part), `execute.cpp` (where
  Members A and B add instructions by switching on `decode().op`), and `iss.cpp` (`main()`).
- Wrote `machine.hpp`: a documented interface for A and B (registers, flags, `set_reg`,
  `mem_read`, `mem_write`, `fetch16`, `taken_branch`, `bl_extra`, `svc`, `fault`).
- Wrote `machine.cpp`:
  - memory map (1 MB ROM, 256 KB RAM) with alignment checked before BUS
  - faults as a C++ exception, so a faulting instruction doesn't retire
  - reset (sp, pc and INVSTATE from the vector table, lr = 0xFFFFFFFF)
  - fetch loop with the `--max-instr` LIMIT
  - SVC services: EXIT and the console services (PUTCHAR, PUTS, PUTINT, PUTHEX, GETCHAR,
    GETINT), plus CYCLES, RAND, DUMP_REGS, DUMP_MEM, TRACE_ON and TRACE_OFF
  - the `--trace` file and the cycle counter (including `--cpu m0plus`)
- Made Marwan's dump loader stricter: a bad line exits 253, and `.text` can span several
  ranges.
- Command line: `--cpu` must be `m0` or `m0plus`, and numbers are checked.
- Makefile: builds every `.cpp` file, adds `test-cp2` and `test-ours`. Added `.gitignore`
  and stopped tracking `iss.exe` and `iss.pdb`.
- Test programs in `tests/`: `getint_rules`, `fault_unaligned_rom_store`.

## CP3

### Member A: Marwan Aboelnour
- Wrote three test programs:
  - `ldm_base_in_list`: LDM with the base register in the list.
  - `push_pop_all`: PUSH and POP with all low registers.
  - `fault_bus_push`: PUSH past the bottom of RAM gives a BUS fault.

### Member B: Adham Abotarboush
- Wrote six test programs, aimed at the corners the handout lists and at the two faults
  no other test covered:
  - `carry_overflow`: 0xFFFFFFFF + 1 and its carry, signed overflow on ADDS and SUBS,
    and the CMP borrow. The flags are printed with MOV and branches only.
  - `reg_shifts`: LSLS, LSRS, ASRS and RORS by a register holding 0, 31, 32, 33, 255
    and 0x120 (only the bottom byte counts).
  - `blx_fnptr`: calls through a function pointer with BLX, MOV pc as a plain branch,
    and BLX lr (the target is read before lr changes).
  - `cond_branches`: every B<cond> after signed and unsigned compares, including one
    with signed overflow.
  - `fault_invstate_bx`: BX to an address with bit 0 clear is INVSTATE at the BX.
  - `fault_undefined`: BKPT, which is not in our subset, is UNDEFINED.
- All expected output, exit status and traces come from refiss.

### Member C: Farah Habib
- Added the CP3 SVC services to `machine.cpp`:
  - `READ` (0x22): reads from stdin into memory, sharing the input with GETCHAR and GETINT.
    A bad descriptor returns -9; at end of input it returns 0 and leaves the buffer alone.
  - `WRITE` (0x23): writes a block of memory to stdout or stderr.
  - `INSTRET` (0x30): number of instructions retired, counting the SVC itself.
- Test programs in `tests/`: `io_edge_cases` (READ and WRITE edge cases) and
  `fault_bus_read_into_rom` (READ into ROM gives a BUS fault).
- Makefile: added `test-cp3` and `test-final`.
- `README.md` with the build, run and test instructions.

## Final

### Member A: Marwan Aboelnour
- Cycle counting extension: wrote the demo program `programs/cycles_demo/cycles_demo.s`
  and its dump. It measures `strlen` with INSTRET and CYCLES and prints the counts; run it
  with `--cpu m0` and `--cpu m0plus` to get the CPI on both cores. Its output and trace
  match refiss on both cores.

### Member C: Farah Habib
- Debugging aids extension: TRACE_ON, TRACE_OFF, DUMP_MEM and RAND are in `machine.cpp`
  (written for CP2).
- Demo program `programs/debug_demo/debug_demo.s` and its dump: fills an array of 10 words
  with RAND, dumps it with DUMP_MEM, sorts it with insertion sort while only the sort is
  traced, then dumps and prints it again. Its output and trace match refiss.
- The same program as a test, `tests/debug_aids_sort`, with the expected output, stderr
  and trace from refiss.

### Bonus: Beat GCC (Member C: Farah Habib)
- Hand-written Thumb `popcount32` (`programs/beat_gcc/popcount32.s`): clears the lowest
  1 bit each time (`x & (x - 1)`), so it loops once per 1 bit. 16 bytes against GCC
  -O2's 22, and fewer executed instructions for every input (495 against 1044 on the
  10 test inputs).
- `programs/beat_gcc/beat_gcc.c` measures both with INSTRET in one program; the results
  and how to reproduce them are in `programs/beat_gcc/README.md`. Same output on our
  simulator and refiss.
- Test `tests/beat_gcc_popcount`.

### Bonus: Beat GCC (Member A: Marwan Aboelnour)
- Hand-written `popcount32` in `programs/beat_gcc_member_A/popcount32.s`: 16 bytes
  against GCC's 22, and 495 instructions against 1044 on 10 inputs.
- Test `tests/beat_gcc_a_popcount`. Same output and trace on our simulator and refiss.
