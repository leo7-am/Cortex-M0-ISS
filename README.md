# Cortex-M0 ISS

CSCE 2303 project: an instruction set simulator for the Arm Cortex-M0 (ARMv6-M Thumb), in C++17.

## Build

Needs `g++` (or `clang++`) and `make`. Works on Linux and macOS.

```
make
```

This builds `./iss` from the files in `src/`.

## Run

```
./iss [--disasm] [--trace FILE] [--max-instr N] [--seed N] [--cpu m0|m0plus] PROGRAM
```

`PROGRAM` is a `readelf -x` section dump (`.dump`), or a raw binary loaded at address 0 if
the name ends in `.bin`. The program's stdin is the simulator's stdin.

Examples:

```
./iss --disasm programs/fib/fib.dump
echo 10 | ./iss programs/fib/fib.dump
echo 10 | ./iss --trace trace.txt programs/fib/fib.dump
./iss --trace sort.trace programs/debug_demo/debug_demo.dump   # debugging aids demo
```

Exit status: the program's EXIT status, 2 for a bad command line, 253 if the program can't
be loaded, 254 when `--max-instr` is reached, 255 on a fault.

## Tests

Needs Python 3.

```
make test-cp1      # disassembly tests
make test-cp2
make test-cp3
make test-final
make test-ours     # our own tests in tests/
```

## Layout

| Path | Contents |
|---|---|
| `src/decoder.cpp` | decoder and `--disasm` |
| `src/execute.cpp`, `src/alu.cpp` | the instructions |
| `src/machine.cpp` | memory, loader, reset, fetch loop, faults, SVC services, trace, cycles |
| `src/iss.cpp` | command line |
| `programs/` | our CP1 Thumb programs, the extension demos, the Beat GCC versions and `calc` (the large C program), with their dumps |
| `comparison/` | the Thumb vs RV32I comparison study: sources, harnesses, `measure.py`, `results.md` and `report.md` |
| `tests/` | our test programs |
| `public-tests/` | the course's public tests and `run_tests.py` |

## Sources

We wrote the simulator from the ARMv6-M Architecture Reference Manual and the handout, and used
refiss only as a black box to compare outputs and traces. We did not use or read any other
simulator.
