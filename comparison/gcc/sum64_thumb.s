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
	.file	"sum64.c"
	.text
	.align	1
	.p2align 2,,3
	.global	sum64
	.syntax unified
	.code	16
	.thumb_func
	.type	sum64, %function
sum64:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, lr}
	cmp	r1, #0
	ble	.L4
	lsls	r1, r1, #3
	adds	r2, r0, r1
	movs	r3, r0
	movs	r1, #0
	movs	r0, #0
.L3:
	ldmia	r3!, {r4, r5}
	adds	r0, r0, r4
	adcs	r1, r1, r5
	cmp	r3, r2
	bne	.L3
.L1:
	@ sp needed
	pop	{r4, r5, pc}
.L4:
	movs	r0, #0
	movs	r1, #0
	b	.L1
	.size	sum64, .-sum64
	.ident	"GCC: (15:13.2.rel1-2) 13.2.1 20231009"
