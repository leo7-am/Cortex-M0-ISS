#!/usr/bin/env python3
"""Comparison study: build every version, measure it, and write results.md.

Run from the repository root:
    python3 comparison/measure.py --rars path/to/rars1_6.jar --kit path/to/csce2303-m0-iss-student-v1.1

Needs: arm-none-eabi-gcc (13.2), riscv64-unknown-elf-gcc (13.2), java, RARS 1.6,
the course kit (for tools/build_dump.py) and ./iss built with make.
"""

import argparse
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

PROGRAMS = ["my_strlen", "bubble_sort", "fib", "sum64"]

TEXT = "The quick brown fox jumps over the lazy dog"
WORDS = [37, -5, 12, 99, 0, 64, -42, 7, 23, 81, 15, -1, 56, 3, 70, 28, -17, 45, 9, 31]
FIB_N = 15
VALUES = [
    0x00000000FFFFFFFF, 0x00000001FFFFFFFF, 0x0000000080000000, 0x00000000C0000000,
    0x0123456789ABCDEF, 0x00000000FFFFFFF0, 0x0000000000000010, 0x00000010F0F0F0F0,
    0x0000000000000001, 0x00000000FFFFFFFF, 0x0000ABCD12345678, 0x00000000DEADBEEF,
    0x0000000100000000, 0x00000000FEDCBA98, 0x0000000000000000, 0x000000007FFFFFFF,
]

THUMB_FLAGS = ["-mcpu=cortex-m0", "-mthumb", "-O2", "-ffreestanding", "-fno-builtin"]
RV_FLAGS = ["-march=rv32i", "-mabi=ilp32", "-O2", "-ffreestanding", "-fno-builtin"]


def run(cmd, **kw):
    return subprocess.run(cmd, check=True, capture_output=True, text=True, **kw)


def expected(prog):
    if prog == "my_strlen":
        return str(len(TEXT))
    if prog == "bubble_sort":
        return " ".join(str(w) for w in sorted(WORDS))
    if prog == "fib":
        a, b = 0, 1
        for _ in range(FIB_N):
            a, b = b, a + b
        return str(a)
    s = sum(VALUES) & 0xFFFFFFFFFFFFFFFF
    return "0x%08X 0x%08X" % (s >> 32, s & 0xFFFFFFFF)


# ---------------------------------------------------------------- sizes

def text_size(readelf, obj):
    out = run([readelf, "-SW", obj]).stdout
    for line in out.splitlines():
        f = line.replace("[", " ").replace("]", " ").split()
        if ".text" in f:
            i = f.index(".text")
            return int(f[i + 4], 16)
    raise RuntimeError("no .text in " + obj)


def build_objects():
    os.makedirs(os.path.join(HERE, "build"), exist_ok=True)
    os.makedirs(os.path.join(HERE, "gcc"), exist_ok=True)
    sizes = {}
    for p in PROGRAMS:
        c = os.path.join(HERE, "src", "c", p + ".c")
        b = os.path.join(HERE, "build")
        run(["arm-none-eabi-gcc"] + THUMB_FLAGS + ["-c", c, "-o", f"{b}/{p}_c_thumb.o"])
        run(["arm-none-eabi-gcc"] + THUMB_FLAGS + ["-S", c, "-o", f"{HERE}/gcc/{p}_thumb.s"])
        run(["riscv64-unknown-elf-gcc"] + RV_FLAGS + ["-c", c, "-o", f"{b}/{p}_c_rv32i.o"])
        run(["riscv64-unknown-elf-gcc"] + RV_FLAGS + ["-S", c, "-o", f"{HERE}/gcc/{p}_rv32i.s"])
        run(["arm-none-eabi-gcc", "-x", "assembler", "-mcpu=cortex-m0", "-mthumb", "-c",
             f"{HERE}/src/thumb/{p}.s", "-o", f"{b}/{p}_hand_thumb.o"])
        run(["riscv64-unknown-elf-gcc", "-x", "assembler", "-march=rv32i", "-mabi=ilp32", "-c",
             f"{HERE}/src/rv32i/{p}.s", "-o", f"{b}/{p}_hand_rv32i.o"])
        sizes[(p, "hand", "thumb")] = text_size("arm-none-eabi-readelf", f"{b}/{p}_hand_thumb.o")
        sizes[(p, "c", "thumb")] = text_size("arm-none-eabi-readelf", f"{b}/{p}_c_thumb.o")
        sizes[(p, "hand", "rv32i")] = text_size("riscv64-unknown-elf-readelf", f"{b}/{p}_hand_rv32i.o")
        sizes[(p, "c", "rv32i")] = text_size("riscv64-unknown-elf-readelf", f"{b}/{p}_c_rv32i.o")
    return sizes


# ---------------------------------------------------------------- Thumb harness

def thumb_body(p, version):
    """The function's code, as it goes into the harness."""
    if version == "hand":
        src = open(f"{HERE}/src/thumb/{p}.s").read()
        src = src[src.index("        .text"):]
        return src
    keep = []
    for line in open(f"{HERE}/gcc/{p}_thumb.s"):
        if re.match(r"\s*\.(file|eabi_attribute|ident|arch|cpu|fpu|section|syntax)\b", line):
            continue
        keep.append(line.rstrip("\n"))
    return "\n".join(keep) + "\n"


def thumb_args(p):
    return {
        "my_strlen": "        ldr     r0, =input_text\n",
        "bubble_sort": "        ldr     r0, =words\n        movs    r1, #20\n",
        "fib": "        movs    r0, #15\n",
        "sum64": "        ldr     r0, =values\n        movs    r1, #16\n",
    }[p]


def thumb_block(p, target, svc, label):
    s = ""
    if p == "bubble_sort":
        s += "        bl      reset_words\n"
    s += f"""        svc     #{svc}
        mov     r6, r0
{thumb_args(p)}        bl      {target}
        mov     r4, r0
        mov     r5, r1
        svc     #{svc}
        subs    r6, r0, r6
        ldr     r0, ={label}
        svc     #0x11
        mov     r0, r6
        svc     #0x12
        movs    r0, #10
        svc     #0x10
"""
    return s


def thumb_result(p):
    if p in ("my_strlen", "fib"):
        return "        mov     r0, r4\n        svc     #0x12\n"
    if p == "sum64":
        return ("        mov     r0, r5\n        svc     #0x13\n        movs    r0, #' '\n        svc     #0x10\n"
                "        mov     r0, r4\n        svc     #0x13\n")
    return """        ldr     r4, =words
        movs    r5, #20
print_loop:
        ldr     r0, [r4]
        svc     #0x12
        adds    r4, #4
        subs    r5, #1
        beq     print_done
        movs    r0, #' '
        svc     #0x10
        b       print_loop
print_done:
"""


def thumb_harness(p, version):
    s = """@ main(void) is not used: entry is _start.
@ Generated by comparison/measure.py: measures one function with INSTRET and CYCLES.
@ Each measurement is done twice, once calling the function and once calling empty
@ (just bx lr), with exactly the same code around the call.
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
"""
    s += thumb_block(p, p, "0x30", "s_instret_fn")
    s += "        ldr     r0, =s_result\n        svc     #0x11\n" + thumb_result(p)
    s += "        movs    r0, #10\n        svc     #0x10\n"
    s += thumb_block(p, "empty", "0x30", "s_instret_empty")
    s += thumb_block(p, p, "0x31", "s_cycles_fn")
    s += thumb_block(p, "empty", "0x31", "s_cycles_empty")
    s += "        movs    r0, #0\n        svc     #0x00\n\n"
    if p == "bubble_sort":
        s += """        .thumb_func
reset_words:
        ldr     r0, =words_init
        ldr     r1, =words
        movs    r2, #20
reset_loop:
        ldr     r3, [r0]
        str     r3, [r1]
        adds    r0, #4
        adds    r1, #4
        subs    r2, #1
        bne     reset_loop
        bx      lr

"""
    s += "        .thumb_func\nempty:\n        bx      lr\n        .ltorg\n\n"
    s += "        .balign 4\nfn_begin:\n" + thumb_body(p, version) + "        .balign 4\nfn_end:\n\n"
    s += "        .section .rodata\n"
    s += 's_instret_fn:    .asciz "instret function: "\n'
    s += 's_instret_empty: .asciz "instret empty:    "\n'
    s += 's_cycles_fn:     .asciz "cycles function:  "\n'
    s += 's_cycles_empty:  .asciz "cycles empty:     "\n'
    s += 's_result:        .asciz "result: "\n'
    s += f'input_text:      .asciz "{TEXT}"\n'
    s += "        .balign 8\n"
    if p == "bubble_sort":
        s += "words_init:\n        .word   " + ", ".join(str(w) for w in WORDS) + "\n"
        s += "\n        .data\n        .balign 4\nwords:\n        .space  80\n"
    s += "values:\n"
    for v in VALUES:
        s += "        .word   0x%08X, 0x%08X\n" % (v & 0xFFFFFFFF, v >> 32)
    return s


# ---------------------------------------------------------------- RARS harness

def rars_body(p, version):
    if version == "hand":
        return open(f"{HERE}/src/rv32i/{p}.s").read()
    keep = []
    for line in open(f"{HERE}/gcc/{p}_rv32i.s"):
        if re.match(r"\s*\.(file|option|attribute|ident|section|size|type|align|p2align)\b", line):
            continue
        line = re.sub(r"\.L(\w+)", lambda m: f"L_{p}_{m.group(1)}", line)
        keep.append(line.rstrip("\n"))
    return "\n".join(keep) + "\n"


def rars_harness(p, version, target):
    s = "# Generated by comparison/measure.py. RARS counts every instruction executed (option ic);\n"
    s += "# the same file calling empty (just ret) gives the harness cost to subtract.\n"
    s += "        .data\n"
    s += f'input_text: .asciz "{TEXT}"\n        .align 2\n'
    s += "words:  .word   " + ", ".join(str(w) for w in WORDS) + "\n"
    s += "values:\n"
    for v in VALUES:
        s += "        .word   0x%08X, 0x%08X\n" % (v & 0xFFFFFFFF, v >> 32)
    s += "\n        .text\nmain:\n"
    s += {
        "my_strlen": "        la      a0, input_text\n",
        "bubble_sort": "        la      a0, words\n        li      a1, 20\n",
        "fib": "        li      a0, 15\n",
        "sum64": "        la      a0, values\n        li      a1, 16\n",
    }[p]
    s += f"        jal     {target}\n"
    if p in ("my_strlen", "fib"):
        s += "        li      a7, 1\n        ecall\n"
    elif p == "sum64":
        s += ("        mv      s0, a0\n        mv      a0, a1\n        li      a7, 34\n        ecall\n"
              "        li      a0, 32\n        li      a7, 11\n        ecall\n"
              "        mv      a0, s0\n        li      a7, 34\n        ecall\n")
    else:
        s += """        la      s0, words
        li      s1, 20
print_loop:
        lw      a0, 0(s0)
        li      a7, 1
        ecall
        addi    s0, s0, 4
        addi    s1, s1, -1
        beqz    s1, print_done
        li      a0, 32
        li      a7, 11
        ecall
        j       print_loop
print_done:
"""
    s += "        li      a7, 10\n        ecall\n\nempty:\n        ret\n\n"
    s += rars_body(p, version)
    return s


# ---------------------------------------------------------------- running

def run_iss(dump, cpu, trace=None):
    cmd = [os.path.join(ROOT, "iss"), "--cpu", cpu]
    if trace:
        cmd += ["--trace", trace]
    out = run(cmd + [dump]).stdout
    vals = {}
    for line in out.splitlines():
        k, _, v = line.partition(":")
        vals[k.strip()] = v.strip()
    return vals


def symbol(elf, name):
    for line in run(["arm-none-eabi-nm", elf]).stdout.splitlines():
        f = line.split()
        if f[-1] == name:
            return int(f[0], 16)
    raise RuntimeError(name)


def run_rars(jar, path):
    r = subprocess.run(["java", "-jar", jar, "nc", "ic", "me", path], capture_output=True, text=True)
    count = int(r.stderr.strip().splitlines()[-1])
    return r.stdout.strip(), count


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--rars", required=True, help="path to rars1_6.jar")
    ap.add_argument("--kit", required=True, help="path to the course kit folder")
    a = ap.parse_args()

    sizes = build_objects()
    os.makedirs(f"{HERE}/harness/thumb", exist_ok=True)
    os.makedirs(f"{HERE}/harness/rars", exist_ok=True)

    rows = []
    for p in PROGRAMS:
        for version in ("hand", "c"):
            name = f"{p}_{version}"
            # Thumb
            path = f"{HERE}/harness/thumb/{name}.s"
            open(path, "w").write(thumb_harness(p, version))
            run([sys.executable, os.path.join(a.kit, "tools", "build_dump.py"), path])
            dump = path[:-2] + ".dump"
            elf = path[:-2] + ".elf"
            m0 = run_iss(dump, "m0", trace=f"{HERE}/build/{name}.trace")
            m0p = run_iss(dump, "m0plus")
            if m0["result"] != expected(p) or m0p["result"] != expected(p):
                sys.exit(f"{name}: wrong result {m0['result']!r}, expected {expected(p)!r}")
            instr = int(m0["instret function"]) - int(m0["instret empty"]) + 1
            cyc_m0 = int(m0["cycles function"]) - int(m0["cycles empty"]) + 3
            cyc_m0p = int(m0p["cycles function"]) - int(m0p["cycles empty"]) + 2
            # cross-check: trace lines inside the function, which is called twice
            lo, hi = symbol(elf, "fn_begin"), symbol(elf, "fn_end")
            n = sum(1 for line in open(f"{HERE}/build/{name}.trace") if lo <= int(line[:8], 16) < hi)
            if n != 2 * instr:
                sys.exit(f"{name}: INSTRET says {instr}, trace says {n // 2}")
            # RV32I
            rpath = f"{HERE}/harness/rars/{name}.s"
            epath = f"{HERE}/harness/rars/{name}_empty.s"
            open(rpath, "w").write(rars_harness(p, version, p))
            open(epath, "w").write(rars_harness(p, version, "empty"))
            out, with_fn = run_rars(a.rars, rpath)
            _, with_empty = run_rars(a.rars, epath)
            if out.lower() != expected(p).lower():
                sys.exit(f"{name} (RARS): wrong result {out!r}, expected {expected(p)!r}")
            rv_instr = with_fn - with_empty + 1
            rows.append((p, version, sizes[(p, version, "thumb")], sizes[(p, version, "rv32i")],
                         instr, rv_instr, cyc_m0, cyc_m0p))
            print(f"{name:18} ok", file=sys.stderr)

    with open(f"{HERE}/results.md", "w") as f:
        f.write("# Measured results\n\nGenerated by `comparison/measure.py`.\n\n")
        f.write("| Program | Version | Thumb bytes | RV32I bytes | Thumb instr | RV32I instr "
                "| M0 cycles | M0 CPI | M0+ cycles | M0+ CPI |\n")
        f.write("|---|---|---:|---:|---:|---:|---:|---:|---:|---:|\n")
        for p, v, ts, rs, ti, ri, c0, c1 in rows:
            f.write(f"| {p} | {'hand' if v == 'hand' else 'C -O2'} | {ts} | {rs} | {ti} | {ri} "
                    f"| {c0} | {c0 / ti:.2f} | {c1} | {c1 / ti:.2f} |\n")
    print(open(f"{HERE}/results.md").read())


if __name__ == "__main__":
    main()
