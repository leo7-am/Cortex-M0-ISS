	.file	"my_strlen.c"
	.option nopic
	.attribute arch, "rv32i2p1"
	.attribute unaligned_access, 0
	.attribute stack_align, 16
	.text
	.align	2
	.globl	my_strlen
	.type	my_strlen, @function
my_strlen:
	lbu	a5,0(a0)
	beq	a5,zero,.L4
	mv	a5,a0
.L3:
	lbu	a4,1(a5)
	addi	a5,a5,1
	bne	a4,zero,.L3
	sub	a0,a5,a0
	ret
.L4:
	li	a0,0
	ret
	.size	my_strlen, .-my_strlen
	.ident	"GCC: (13.2.0-11ubuntu1+12) 13.2.0"
