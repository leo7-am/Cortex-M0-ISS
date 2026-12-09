# size_t my_strlen(const char *s)
# a0 = s, returns the number of bytes before the NUL
        .text
        .globl  my_strlen
my_strlen:
        mv      t0, a0
strlen_loop:
        lbu     t1, 0(t0)
        addi    t0, t0, 1
        bnez    t1, strlen_loop         # compare and branch in one instruction
        sub     a0, t0, a0
        addi    a0, a0, -1              # t0 went one past the NUL
        ret
