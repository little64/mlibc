// cp_syscall.S — Little64 cancellation-point syscall wrapper
//
// This is called for cancellable syscalls to check if the thread has been
// cancelled before or after the syscall. If cancelled, it calls
// __mlibc_do_cancel() instead.
//
// Prototype:
//   __mlibc_do_asm_cp_syscall(sc_nr, arg1, arg2, arg3, arg4, arg5, arg6)
//                               R10,  R9,   R8,   R7,   R6,   R5,  [sp]
//
// We rearrange: R10 -> R4 (syscall nr), shift args down.
// The TCB cancelBits field is at -(sizeof(Tcb) - offsetof(Tcb, cancelBits))
// from the thread pointer. For little64 (same as riscv64): offset = -96.

.section .text
.global __mlibc_do_asm_cp_syscall
.global __mlibc_syscall_begin
.global __mlibc_syscall_end
.type __mlibc_do_asm_cp_syscall, @function
__mlibc_do_asm_cp_syscall:
	// Rearrange arguments:
	// R10 = syscall number -> R4
	// R9 = arg1 -> R10
	// R8 = arg2 -> R9
	// R7 = arg3 -> R8
	// R6 = arg4 -> R7
	// R5 = arg5 -> R6
	// [sp] = arg6 -> R5
	MOVE R10, R4
	MOVE R9, R10
	MOVE R8, R9
	MOVE R7, R8
	MOVE R6, R7
	MOVE R5, R6
	LOAD [R13], R5          // arg6 from stack

	// Read TP to check cancelBits
	// TP selector = 0x8000
	LDI #0, R3
	LDI.S1 #128, R3        // R3 = 0x8000
	LSR R3, R3              // R3 = thread pointer

	// cancelBits is at TP - 96 (sizeof(Tcb) - offsetof(Tcb, cancelBits))
	LDI #96, R12
	SUB R12, R3
	WORD_LOAD [R3], R3      // R3 = cancelBits

__mlibc_syscall_begin:
	// Check tcbCancelEnableBit (1 << 0) and tcbCancelTriggerBit (1 << 2)
	// If both are set (bits 0 and 2 = 0x5), we should cancel
	LDI #5, R12             // (1 << 0) | (1 << 2)
	AND R12, R3
	TEST R12, R3            // Are both bits set?
	JUMP.Z @.do_cancel

	SYSCALL
__mlibc_syscall_end:
	MOVE R14, PC

.do_cancel:
	LDI64 __mlibc_do_cancel, R1
	MOVE R15, R14+2
	MOVE R1, R15
	STOP

.section .note.GNU-stack,"",@progbits
