	.cpu cortex-m0
	.arch armv6s-m
	.fpu softvfp
	.eabi_attribute 20, 1
	.eabi_attribute 21, 1
	.eabi_attribute 23, 3
	.eabi_attribute 24, 1
	.eabi_attribute 25, 1
	.eabi_attribute 26, 1
	.eabi_attribute 30, 2
	.eabi_attribute 34, 0
	.eabi_attribute 18, 4
	.file	"bubble_sort.c"
	.text
	.align	1
	.p2align 2,,3
	.global	bubble_sort
	.syntax unified
	.code	16
	.thumb_func
	.type	bubble_sort, %function
bubble_sort:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	subs	r1, r1, #1
	push	{r4, lr}
	cmp	r1, #0
	ble	.L1
	lsls	r1, r1, #2
	adds	r4, r0, r1
.L3:
	movs	r3, r0
.L5:
	ldr	r2, [r3]
	ldr	r1, [r3, #4]
	cmp	r2, r1
	ble	.L4
	str	r1, [r3]
	str	r2, [r3, #4]
.L4:
	adds	r3, r3, #4
	cmp	r3, r4
	bne	.L5
	subs	r4, r4, #4
	cmp	r0, r4
	bne	.L3
.L1:
	@ sp needed
	pop	{r4, pc}
	.size	bubble_sort, .-bubble_sort
	.ident	"GCC: (15:13.2.rel1-2) 13.2.1 20231009"
