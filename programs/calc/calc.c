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

#define LINE_MAX  128
#define NAME_MAX  8
#define VAR_MAX   16

#define T_END     0
#define T_NUM     1
#define T_NAME    2
#define T_OP      3
#define T_BAD     4

/* parser state for the line being read */
static char line[LINE_MAX];
static int pos;
static int tok_type;
static int tok_value;
static char tok_name[NAME_MAX + 1];
static char tok_op[3];
static int tok_start;

/* error state: the first error on a line wins */
static int err;
static const char *err_msg;
static int err_col;

/* variables */
static char var_name[VAR_MAX][NAME_MAX + 1];
static int var_value[VAR_MAX];
static int var_count;

static int parse_compare(void);

/* Input: a and b, two strings.
   Output: 1 if they are equal, 0 if not.
*/
static int str_eq(const char *a, const char *b)
{
    while (*a && *a == *b) {
        a++;
        b++;
    }
    return *a == *b;
}

/* Input: dst, a buffer of at least NAME_MAX + 1 bytes, and src, a string.
   Output: none. Copies at most NAME_MAX characters of src into dst.
*/
static void str_copy(char *dst, const char *src)
{
    int i = 0;
    while (src[i] && i < NAME_MAX) {
        dst[i] = src[i];
        i++;
    }
    dst[i] = 0;
}

/* Input: c, a character.
   Output: 1 if c is a letter or an underscore.
*/
static int is_letter(int c)
{
    return (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || c == '_';
}

/* Input: c, a character.
   Output: 1 if c is a decimal digit.
*/
static int is_digit(int c)
{
    return c >= '0' && c <= '9';
}

/* Input: msg, the error text, and col, the column it happened at.
   Output: none. Records the error unless the line already has one.
*/
static void fail(const char *msg, int col)
{
    if (!err) {
        err = 1;
        err_msg = msg;
        err_col = col;
    }
}

/* Input: n and d, unsigned, d not 0; rem, where the remainder goes.
   Output: n / d. Shift-and-subtract, one bit of the quotient per step.
*/
static unsigned udivmod(unsigned n, unsigned d, unsigned *rem)
{
    unsigned q = 0, r = 0;
    for (int i = 31; i >= 0; i--) {
        int top = (r >> 31) & 1;
        r = (r << 1) | ((n >> i) & 1);
        if (top || r >= d) {
            r -= d;
            q |= 1u << i;
        }
    }
    *rem = r;
    return q;
}

/* Input: a and b, signed, b not 0; rem, where the remainder goes.
   Output: a / b rounded toward zero, like C. The remainder has the sign of a.
*/
static int sdivmod(int a, int b, int *rem)
{
    unsigned ua = a < 0 ? 0u - (unsigned)a : (unsigned)a;
    unsigned ub = b < 0 ? 0u - (unsigned)b : (unsigned)b;
    unsigned ur;
    unsigned uq = udivmod(ua, ub, &ur);
    *rem = a < 0 ? -(int)ur : (int)ur;
    return (a < 0) != (b < 0) ? -(int)uq : (int)uq;
}

/* Input: base and exp, with exp >= 0.
   Output: base to the power exp, keeping the low 32 bits. Square-and-multiply.
*/
static int ipow(int base, int exp)
{
    int result = 1;
    while (exp > 0) {
        if (exp & 1)
            result *= base;
        base *= base;
        exp >>= 1;
    }
    return result;
}

/* Input: x >= 0.
   Output: the largest r with r * r <= x, found by binary search.
*/
static int isqrt(int x)
{
    int lo = 0, hi = 46341, rem;
    while (lo < hi) {
        int mid = lo + ((hi - lo + 1) >> 1);
        if (mid <= sdivmod(x, mid, &rem))
            lo = mid;
        else
            hi = mid - 1;
    }
    return lo;
}

/* Input: a and b.
   Output: their greatest common divisor (Euclid), always >= 0.
*/
static int gcd(int a, int b)
{
    int r;
    if (a < 0)
        a = -a;
    if (b < 0)
        b = -b;
    while (b != 0) {
        sdivmod(a, b, &r);
        a = b;
        b = r;
    }
    return a;
}

/* Input: n >= 0.
   Output: 1 if n is prime, else 0. Tries odd divisors up to sqrt(n).
*/
static int is_prime(int n)
{
    int r, limit;
    if (n < 2)
        return 0;
    if (n < 4)
        return 1;
    if ((n & 1) == 0)
        return 0;
    limit = isqrt(n);
    for (int d = 3; d <= limit; d += 2) {
        sdivmod(n, d, &r);
        if (r == 0)
            return 0;
    }
    return 1;
}

/* Input: n >= 0.
   Output: the nth Fibonacci number, low 32 bits, computed with a loop.
*/
static int fib(int n)
{
    int a = 0, b = 1;
    while (n-- > 0) {
        int t = a + b;
        a = b;
        b = t;
    }
    return a;
}

/* Input: name, a variable name.
   Output: its index in the table, or -1 if it does not exist.
*/
static int var_find(const char *name)
{
    for (int i = 0; i < var_count; i++)
        if (str_eq(var_name[i], name))
            return i;
    return -1;
}

/* Input: name and value.
   Output: 1 if it was stored, 0 if the table is full.
*/
static int var_set(const char *name, int value)
{
    int i = var_find(name);
    if (i < 0) {
        if (var_count == VAR_MAX)
            return 0;
        i = var_count++;
        str_copy(var_name[i], name);
    }
    var_value[i] = value;
    return 1;
}

/* Input: none.
   Output: the length of the next input line stored in line[] without its newline,
   or -1 at the end of input. Characters past LINE_MAX - 1 are dropped.
*/
static int read_line(void)
{
    int n = 0, c = iss_getchar();
    if (c < 0)
        return -1;
    while (c >= 0 && c != '\n') {
        if (c != '\r' && n < LINE_MAX - 1)
            line[n++] = (char)c;
        c = iss_getchar();
    }
    line[n] = 0;
    return n;
}

/* Input: none (reads line[] at pos).
   Output: none. Reads the next token into tok_type and its value, name or operator.
*/
static void next_token(void)
{
    while (line[pos] == ' ' || line[pos] == '\t')
        pos++;
    tok_start = pos;
    char c = line[pos];
    if (c == 0) {
        tok_type = T_END;
        return;
    }
    if (is_digit(c)) {
        unsigned v = 0;
        while (is_digit(line[pos])) {
            v = v * 10 + (unsigned)(line[pos] - '0');
            pos++;
        }
        tok_type = T_NUM;
        tok_value = (int)v;
        return;
    }
    if (is_letter(c)) {
        int n = 0;
        while (is_letter(line[pos]) || is_digit(line[pos])) {
            if (n < NAME_MAX)
                tok_name[n++] = line[pos];
            pos++;
        }
        tok_name[n] = 0;
        tok_type = T_NAME;
        return;
    }
    tok_type = T_OP;
    tok_op[0] = c;
    tok_op[1] = 0;
    pos++;
    if ((c == '<' || c == '>' || c == '=' || c == '!') && line[pos] == '=') {
        tok_op[1] = '=';
        tok_op[2] = 0;
        pos++;
        return;
    }
    if (c == '!' || !(c == '+' || c == '-' || c == '*' || c == '/' || c == '%' || c == '^'
                      || c == '(' || c == ')' || c == ',' || c == '<' || c == '>' || c == '=')) {
        tok_type = T_BAD;
    }
}

/* Input: op, an operator string.
   Output: 1 if the current token is that operator.
*/
static int tok_is(const char *op)
{
    return tok_type == T_OP && str_eq(tok_op, op);
}

/* Input: none (the current token is a function name followed by '(').
   Output: the function's value. Reads the arguments and the closing ')'.
*/
static int call_function(void)
{
    char name[NAME_MAX + 1];
    int args[2];
    int nargs = 0, col = tok_start, rem;
    str_copy(name, tok_name);
    next_token();
    next_token();
    if (!tok_is(")")) {
        for (;;) {
            int v = parse_compare();
            if (nargs < 2)
                args[nargs] = v;
            nargs++;
            if (!tok_is(","))
                break;
            next_token();
        }
    }
    if (!tok_is(")")) {
        fail("expected )", tok_start);
        return 0;
    }
    next_token();
    if (err)
        return 0;

    int want = (str_eq(name, "min") || str_eq(name, "max") || str_eq(name, "gcd")
                || str_eq(name, "lcm")) ? 2 : 1;
    if (str_eq(name, "abs") || str_eq(name, "sqrt") || str_eq(name, "fib")
        || str_eq(name, "isprime") || want == 2) {
        if (nargs != want) {
            fail("wrong number of arguments", col);
            return 0;
        }
    } else {
        fail("unknown function", col);
        return 0;
    }

    if (str_eq(name, "abs"))
        return args[0] < 0 ? -args[0] : args[0];
    if (str_eq(name, "min"))
        return args[0] < args[1] ? args[0] : args[1];
    if (str_eq(name, "max"))
        return args[0] > args[1] ? args[0] : args[1];
    if (str_eq(name, "gcd"))
        return gcd(args[0], args[1]);
    if (str_eq(name, "lcm")) {
        int g = gcd(args[0], args[1]);
        if (g == 0)
            return 0;
        int l = sdivmod(args[0], g, &rem) * args[1];
        return l < 0 ? -l : l;
    }
    if (args[0] < 0) {
        fail("argument must not be negative", col);
        return 0;
    }
    if (str_eq(name, "sqrt"))
        return isqrt(args[0]);
    if (str_eq(name, "fib"))
        return fib(args[0]);
    return is_prime(args[0]);
}

/* Input: none.
   Output: the value of a number, variable, function call or (expression).
*/
static int parse_primary(void)
{
    if (tok_type == T_NUM) {
        int v = tok_value;
        next_token();
        return v;
    }
    if (tok_type == T_NAME) {
        while (line[pos] == ' ')
            pos++;
        if (line[pos] == '(')
            return call_function();
        int i = var_find(tok_name);
        if (i < 0) {
            fail("unknown variable", tok_start);
            next_token();
            return 0;
        }
        next_token();
        return var_value[i];
    }
    if (tok_is("(")) {
        int open = tok_start;
        next_token();
        int v = parse_compare();
        if (!tok_is(")"))
            fail("missing )", open);
        else
            next_token();
        return v;
    }
    if (tok_type == T_END)
        fail("expression ends too early", tok_start);
    else
        fail("unexpected symbol", tok_start);
    return 0;
}

/* Input: none.
   Output: the value of a primary with any number of leading + or - signs.
*/
static int parse_unary(void)
{
    if (tok_is("-")) {
        next_token();
        return -parse_unary();
    }
    if (tok_is("+")) {
        next_token();
        return parse_unary();
    }
    return parse_primary();
}

/* Input: none.
   Output: the value of a ^ b ^ c, which groups to the right like in maths.
*/
static int parse_power(void)
{
    int base = parse_unary();
    if (tok_is("^")) {
        int col = tok_start;
        next_token();
        int exp = parse_power();
        if (exp < 0) {
            fail("negative power", col);
            return 0;
        }
        return ipow(base, exp);
    }
    return base;
}

/* Input: none.
   Output: the value of a chain of *, / and %, left to right.
*/
static int parse_term(void)
{
    int v = parse_power();
    while (tok_is("*") || tok_is("/") || tok_is("%")) {
        char op = tok_op[0];
        int col = tok_start, rem;
        next_token();
        int rhs = parse_power();
        if (op == '*') {
            v *= rhs;
        } else if (rhs == 0) {
            fail("division by zero", col);
            return 0;
        } else {
            int q = sdivmod(v, rhs, &rem);
            v = op == '/' ? q : rem;
        }
    }
    return v;
}

/* Input: none.
   Output: the value of a chain of + and -, left to right.
*/
static int parse_sum(void)
{
    int v = parse_term();
    while (tok_is("+") || tok_is("-")) {
        char op = tok_op[0];
        next_token();
        int rhs = parse_term();
        v = op == '+' ? v + rhs : v - rhs;
    }
    return v;
}

/* Input: none.
   Output: the value of one comparison, 1 for true and 0 for false, or of a sum if
   there is no comparison.
*/
static int parse_compare(void)
{
    int v = parse_sum();
    if (tok_is("<") || tok_is(">") || tok_is("<=") || tok_is(">=") || tok_is("==")
        || tok_is("!=")) {
        char a = tok_op[0], b = tok_op[1];
        next_token();
        int rhs = parse_sum();
        if (a == '<')
            v = b ? v <= rhs : v < rhs;
        else if (a == '>')
            v = b ? v >= rhs : v > rhs;
        else if (a == '=')
            v = v == rhs;
        else
            v = v != rhs;
    }
    return v;
}

/* Input: none.
   Output: none. Prints every variable and its value.
*/
static void list_vars(void)
{
    if (var_count == 0) {
        iss_puts("no variables\n");
        return;
    }
    for (int i = 0; i < var_count; i++) {
        iss_puts(var_name[i]);
        iss_puts(" = ");
        iss_putint(var_value[i]);
        iss_putchar('\n');
    }
}

/* Input: none.
   Output: none. Prints the help text.
*/
static void show_help(void)
{
    iss_puts("integers only: + - * / % ^ ( ) and < > <= >= == !=\n");
    iss_puts("name = expr   stores a variable; ans is the last result\n");
    iss_puts("functions: abs min max gcd lcm sqrt fib isprime\n");
    iss_puts("commands: vars help quit\n");
}

/* Input: none.
   Output: none. Prints the current error with a ^ under the column it points at.
*/
static void report_error(void)
{
    iss_puts("  ");
    for (int i = 0; i < err_col; i++)
        iss_putchar(' ');
    iss_puts("^ error: ");
    iss_puts(err_msg);
    iss_putchar('\n');
}

/* Input: none (line[] holds a whole input line).
   Output: 1 to keep going, 0 after quit. Runs one command, assignment or expression.
*/
static int run_line(void)
{
    char target[NAME_MAX + 1];
    int assign = 0;

    pos = 0;
    err = 0;
    next_token();
    if (tok_type == T_END)
        return 1;
    if (tok_type == T_NAME) {
        str_copy(target, tok_name);
        next_token();
        if (tok_type == T_END && str_eq(target, "quit"))
            return 0;
        if (tok_type == T_END && str_eq(target, "vars")) {
            list_vars();
            return 1;
        }
        if (tok_type == T_END && str_eq(target, "help")) {
            show_help();
            return 1;
        }
        if (tok_is("=")) {
            assign = 1;
            next_token();
        } else {
            pos = 0;
            next_token();
        }
    }

    int v = parse_compare();
    if (!err && tok_type != T_END)
        fail(tok_type == T_BAD ? "unknown symbol" : "unexpected symbol", tok_start);
    if (err) {
        report_error();
        return 1;
    }
    if (assign && !var_set(target, v)) {
        iss_puts("error: too many variables\n");
        return 1;
    }
    var_set("ans", v);
    if (assign) {
        iss_puts(target);
        iss_puts(" = ");
    }
    iss_putint(v);
    iss_putchar('\n');
    return 1;
}

/* Input: none.
   Output: 0. Reads lines until quit or the end of input, echoing each one.
*/
int main(void)
{
    int lines = 0, errors_before = 0;
    iss_puts("calc: integer calculator, type help\n");
    while (read_line() >= 0) {
        iss_puts("> ");
        iss_puts(line);
        iss_putchar('\n');
        lines++;
        if (!run_line())
            break;
        if (err)
            errors_before++;
    }
    iss_puts("bye: ");
    iss_putint(lines);
    iss_puts(" lines, ");
    iss_putint(errors_before);
    iss_puts(" errors\n");
    return 0;
}
