# calc: an integer calculator in bare-metal C

The team's large C program. It is built with the course C template (the runtime block at the
top of `calc.c` is unchanged) and links no library: no `printf`, no libgcc. It reads lines from
stdin and evaluates them.

- Integer arithmetic with the usual precedence: `+ - * / % ^` and parentheses, unary minus,
  and the comparisons `< > <= >= == !=`, which give 1 or 0. `^` groups to the right.
- Variables: `name = expr` stores one (up to 16, names up to 8 characters), and `ans` always
  holds the last result.
- Functions: `abs`, `min`, `max`, `gcd`, `lcm`, `sqrt` (integer), `fib`, `isprime`.
- Commands: `vars`, `help`, `quit`.
- Errors (division by zero, unknown variable or function, wrong number of arguments,
  missing `)`, a negative power, unknown symbols) are reported with a `^` under the column
  where they happened, and the program carries on with the next line.

The M0 has no divide instruction and GCC would call a libgcc routine for `/` and `%`, so the
program never uses them: `udivmod` does shift-and-subtract division, and `sdivmod` builds C's
signed division (rounding toward zero) on top of it. `switch` is avoided too, because GCC
compiles large ones for the M0 into a call to a libgcc helper.

501 lines of our own C, not counting the runtime block, comments or blank lines.

## Run

    make
    ./iss programs/calc/calc.dump < programs/calc/input.txt

`input.txt` exercises every feature and error; `expected.out` is refiss v1.1's output for it,
and our simulator prints exactly the same (about 60,000 instructions). To rebuild the dump,
paste `calc.c` into the course C template on Compiler Explorer, or run the kit's
`tools/build_dump.py` on it.
