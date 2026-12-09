	.file	"sum64.c"
	.option nopic
	.attribute arch, "rv32i2p1"
	.attribute unaligned_access, 0
	.attribute stack_align, 16
	.text
	.align	2
	.globl	sum64
	.type	sum64, @function
sum64:
	ble	a1,zero,.L4
	slli	a1,a1,3
	add	a6,a0,a1
	mv	a5,a0
	li	a1,0
	li	a0,0
.L3:
	lw	a4,0(a5)
	lw	a2,4(a5)
	addi	a5,a5,8
	add	a4,a0,a4
	sltu	a3,a4,a0
	add	a1,a1,a2
	mv	a0,a4
	add	a1,a3,a1
	bne	a5,a6,.L3
	ret
.L4:
	li	a0,0
	li	a1,0
	ret
	.size	sum64, .-sum64
	.ident	"GCC: (13.2.0-11ubuntu1+12) 13.2.0"
