// Scrt1.S — Little64 ELF entry point for position-independent executables
//
// Same as crt1.S but uses position-independent addressing.

.section .text
.global _start
.type _start, @function
_start:
	// R13 (SP) already points to the initial stack from the kernel.
	// arg0 (R10) = SP (pointer to argc on stack)
	MOVE R13, R10
	// arg1 (R9) = address of main
	LDI64 main, R9
	// Call __mlibc_entry(sp, main)
	LDI64 __mlibc_entry, R1
	MOVE R15, R14+2
	MOVE R1, R15
	// Should not return
	STOP

.section .note.GNU-stack,"",@progbits
