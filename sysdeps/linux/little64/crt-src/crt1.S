// crt1.S — Little64 ELF entry point for statically linked executables
//
// The kernel sets up the stack with: argc, argv[], envp[], auxv[]
// We pass sp (pointing to argc) as arg0 and &main as arg1 to __mlibc_entry.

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
