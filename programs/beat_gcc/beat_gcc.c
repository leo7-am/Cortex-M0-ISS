/* ===== CSCE 2303 bare-metal runtime: leave this block unchanged =====
 * No headers, standard library, libgcc, heap, or operating system.
 * ARM AAPCS passes arguments/results in r0-r3, matching the course SVC ABI.
 * Naked wrappers contain only basic assembly; the SVC preserves other registers.
 */
#define ISS_CALL __attribute__((naked, noinline, unused)) static
ISS_CALL void iss_putchar(int byte)                     { __asm volatile("svc #0x10\n bx lr"); }
ISS_CALL void iss_puts(const char *text)                 { __asm volatile("svc #0x11\n bx lr"); }
ISS_CALL void iss_putint(int value)                     { __asm volatile("svc #0x12\n bx lr"); }
ISS_CALL void iss_puthex(unsigned value)                { __asm volatile("svc #0x13\n bx lr"); }
ISS_CALL int iss_getchar(void)                          { __asm volatile("svc #0x14\n bx lr"); }
ISS_CALL int iss_getint(void)                           { __asm volatile("svc #0x15\n bx lr"); }
ISS_CALL int iss_read(int fd, void *buf, unsigned n)     { __asm volatile("svc #0x22\n bx lr"); }
ISS_CALL int iss_write(int fd, const void *buf, unsigned n) { __asm volatile("svc #0x23\n bx lr"); }
__attribute__((naked, noreturn)) static void iss_exit(int status) {
    __asm volatile("svc #0x00\n1: b 1b");
}
#undef ISS_CALL
extern unsigned char __bss_start__[], __bss_end__[];
int main(void);
__attribute__((noreturn)) void _start(void) {
    /* The dump loader places .data at its RAM address; clear .bss here. */
    for (unsigned char *p = __bss_start__; p < __bss_end__; ++p) *p = 0;
    iss_exit(main());
}
__attribute__((section(".vectors"), used))
static void *const vectors[2] = { (void *)0x20040000, (void *)_start };
/* ===== end of runtime block: write your program below ===== */

/* Beat GCC bonus (Member C: Farah Habib)
 * popcount32 compiled by GCC -O2 against my hand-written Thumb version.
 * Built with the course C template; the runtime block above is unchanged.
 * The program checks that both give the same answer and prints how many
 * instructions each one executed, measured with INSTRET.
 */

__attribute__((naked, noinline, unused))
static unsigned iss_instret(void) { __asm volatile("svc #0x30\n bx lr"); }

/* The function given by the course, compiled by GCC -O2. */
unsigned int popcount32(unsigned int x) {
    unsigned int count = 0;
    while (x != 0) {
        count += x & 1u;
        x >>= 1;
    }
    return count;
}

/* My version: clear the lowest set bit (x & (x - 1)) until x is 0,
 * so the loop runs once per 1 bit instead of once per bit position. */
unsigned int popcount32_thumb(unsigned int x);
__asm__(
    "        .syntax unified\n"
    "        .text\n"
    "        .balign 2\n"
    "        .global popcount32_thumb\n"
    "        .thumb_func\n"
    "popcount32_thumb:\n"
    "        movs    r1, r0\n"          /* r1 = x, Z = (x == 0) */
    "        beq     2f\n"              /* x == 0: r0 is already 0 */
    "        movs    r0, #0\n"          /* count = 0 */
    "1:      adds    r0, #1\n"          /* count++ */
    "        subs    r2, r1, #1\n"
    "        ands    r1, r2\n"          /* x &= x - 1, Z = (x == 0) */
    "        bne     1b\n"
    "2:      bx      lr\n");

/* Only "bx lr": used to measure the cost of the measuring code itself. */
__attribute__((noinline, noipa))
unsigned int nothing(unsigned int x) { return x; }

typedef unsigned int (*func)(unsigned int);

/* Instructions executed between the two INSTRET reads around one call. */
__attribute__((noinline, noipa))
static unsigned measure(func f, unsigned int x, unsigned int *result) {
    unsigned before = iss_instret();
    *result = f(x);
    unsigned after = iss_instret();
    return after - before;
}

static const unsigned int inputs[] = {
    0x00000000, 0x00000001, 0x00000007, 0x80000000, 0x000000FF,
    0x12345678, 0xAAAAAAAA, 0x0F0F0F0F, 0xDEADBEEF, 0xFFFFFFFF,
};

static void print_row(unsigned x, unsigned count, unsigned gcc, unsigned mine) {
    iss_puthex(x);
    iss_puts("  count ");
    iss_putint(count);
    iss_puts("  gcc ");
    iss_putint(gcc);
    iss_puts("  mine ");
    iss_putint(mine);
    iss_putchar('\n');
}

int main(void) {
    unsigned r, rg, rm;
    /* nothing() is 1 instruction, so everything else in its count is overhead */
    unsigned overhead = measure(nothing, 0, &r) - 1;
    unsigned total_gcc = 0, total_mine = 0;
    int wrong = 0;

    iss_puts("input       count  gcc  mine  (instructions executed in the function)\n");
    for (unsigned i = 0; i < sizeof inputs / sizeof inputs[0]; i++) {
        unsigned x = inputs[i];
        unsigned g = measure(popcount32, x, &rg) - overhead;
        unsigned m = measure(popcount32_thumb, x, &rm) - overhead;
        if (rg != rm) wrong = 1;
        total_gcc += g;
        total_mine += m;
        print_row(x, rm, g, m);
    }
    iss_puts("total gcc ");
    iss_putint(total_gcc);
    iss_puts("  mine ");
    iss_putint(total_mine);
    iss_putchar('\n');
    iss_puts(wrong ? "results differ\n" : "results match\n");
    return wrong;
}
