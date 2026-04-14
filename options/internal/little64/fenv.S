.section .text

// Little64 has no FPU, so all fenv functions are stubs.

.global feclearexcept
.type feclearexcept, @function
feclearexcept:
	LDI #0, R1
	MOVE R14, PC

.global feraiseexcept
.type feraiseexcept, @function
feraiseexcept:
	LDI #0, R1
	MOVE R14, PC

.global fetestexcept
.type fetestexcept, @function
fetestexcept:
	LDI #0, R1
	MOVE R14, PC

.global fegetround
.type fegetround, @function
fegetround:
	LDI #0, R1
	MOVE R14, PC

.global __fesetround
.type __fesetround, @function
__fesetround:
	LDI #0, R1
	MOVE R14, PC

.global fegetenv
.type fegetenv, @function
fegetenv:
	LDI #0, R1
	MOVE R14, PC

.global fesetenv
.type fesetenv, @function
fesetenv:
	LDI #0, R1
	MOVE R14, PC

.section .note.GNU-stack,"",@progbits
