// setjmp/longjmp for Little64
//
// Little64 callee-saved registers: R11 (FP), R14 (LR)
// R13 (SP) is also preserved across calls.
// No FPU registers to save.
//
// jmp_buf layout (3 x 8 = 24 bytes minimum, but we allocate more for sigsetjmp):
//   [0]  R14 (return address / link register)
//   [8]  R11 (frame pointer)
//   [16] R13 (stack pointer)

#include "mlibc-asm/helpers.h"

.hidden __setjmp
.type __setjmp, @function
__setjmp:
	// R10 = pointer to jmp_buf (arg0)
	// t1 (R3) = whether to save signal mask
	STORE [R10], R14
	STORE [R10+2], R11
	STORE [R10+4], R13

	// If t1 (R3) is nonzero, call __sigsetjmp to save signal mask
	TEST R0, R3
	JUMP.Z @1f

	// t1 != 0: tail-call __sigsetjmp(jmp_buf, savesigs=1)
	// R10 already has jmp_buf, R9 already set by sigsetjmp caller
	LDI64 __sigsetjmp, R1
	MOVE R1, R15
1:
	LDI #0, R1
	MOVE R14, PC

.global setjmp
.type setjmp, @function
.global _setjmp
.type _setjmp, @function
setjmp:
_setjmp:
	LDI #0, R3
	LDI64 __setjmp, R1
	MOVE R1, R15

.global sigsetjmp
.type sigsetjmp, @function
sigsetjmp:
	LDI #1, R3
	LDI64 __setjmp, R1
	MOVE R1, R15

.global longjmp
.type longjmp, @function
.global _longjmp
.type _longjmp, @function
longjmp:
_longjmp:
	// R10 = jmp_buf, R9 = return value
	LOAD [R10], R14
	LOAD [R10+2], R11
	LOAD [R10+4], R13

	// Return value: max(R9, 1) — longjmp must never return 0
	MOVE R9, R1
	TEST R0, R1
	JUMP.Z @2f
	MOVE R14, PC
2:
	LDI #1, R1
	MOVE R14, PC

GNU_STACK_NOTE()
