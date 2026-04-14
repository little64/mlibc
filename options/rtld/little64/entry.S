// entry.S — Little64 dynamic linker entry point

.section .text
.global _start
.type _start, @function
_start:
	// Relocate ourselves first
	LDI64 relocateSelf, R1
	MOVE R15, R14+2
	MOVE R1, R15

	// Call interpreterMain(sp)
	MOVE R13, R10
	LDI64 interpreterMain, R1
	MOVE R15, R14+2
	MOVE R1, R15

	// Jump to the returned entry point (in R1)
	MOVE R1, R15

.section .note.GNU-stack,"",@progbits
