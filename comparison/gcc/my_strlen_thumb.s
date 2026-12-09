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
	.file	"my_strlen.c"
	.text
	.align	1
	.p2align 2,,3
	.global	my_strlen
	.syntax unified
	.code	16
	.thumb_func
	.type	my_strlen, %function
my_strlen:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	@ link register save eliminated.
	ldrb	r3, [r0]
	cmp	r3, #0
	beq	.L4
	movs	r3, r0
.L3:
	ldrb	r2, [r3, #1]
	adds	r3, r3, #1
	cmp	r2, #0
	bne	.L3
	subs	r0, r3, r0
.L1:
	@ sp needed
	bx	lr
.L4:
	movs	r0, #0
	b	.L1
	.size	my_strlen, .-my_strlen
	.ident	"GCC: (15:13.2.rel1-2) 13.2.1 20231009"
