	.file	"bubble_sort.c"
	.option nopic
	.attribute arch, "rv32i2p1"
	.attribute unaligned_access, 0
	.attribute stack_align, 16
	.text
	.align	2
	.globl	bubble_sort
	.type	bubble_sort, @function
bubble_sort:
	addi	a5,a1,-1
	ble	a5,zero,.L1
	slli	a5,a5,2
	add	a2,a0,a5
.L3:
	mv	a5,a0
.L5:
	lw	a4,0(a5)
	lw	a3,4(a5)
	ble	a4,a3,.L4
	sw	a3,0(a5)
	sw	a4,4(a5)
.L4:
	addi	a5,a5,4
	bne	a5,a2,.L5
	addi	a2,a2,-4
	bne	a0,a2,.L3
.L1:
	ret
	.size	bubble_sort, .-bubble_sort
	.ident	"GCC: (13.2.0-11ubuntu1+12) 13.2.0"
