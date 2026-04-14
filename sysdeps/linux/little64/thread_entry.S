// thread_entry.S — Little64 thread spawn via clone syscall
//
// __mlibc_spawn_thread(flags, stack, pid_out, child_tid, tls)
//                        R10,   R9,     R8,       R7,   R6
//
// Linux clone syscall: clone(flags, stack, ptid, tls, ctid)
//                              R10,   R9,   R8,  R7,  R6
//
// We need to swap R7 (child_tid) and R6 (tls) to match the kernel's
// expected argument order: ptid=R8, tls=R7, ctid=R6.
//
// The stack (R9) has been prepared by mlibc with:
//   [sp+0] = entry function pointer
//   [sp+8] = user argument
//
// In the child, we pop these and call __mlibc_enter_thread(entry, arg).

.section .text
.global __mlibc_spawn_thread
.type __mlibc_spawn_thread, @function
__mlibc_spawn_thread:
	// Swap R7 (child_tid) <-> R6 (tls)
	MOVE R6, R5
	MOVE R7, R6
	MOVE R5, R7

	// Syscall number for clone = 220
	LDI #220, R4
	SYSCALL

	// Check if we are in the parent (R1 != 0) or child (R1 == 0)
	TEST R0, R1
	JUMP.Z @.child
	// Parent: return clone result in R1
	MOVE R14, PC

.child:
	// Child process: pop entry and arg from stack
	LOAD [R13], R10       // entry function pointer -> arg0
	LOAD [R13+2], R9      // user argument -> arg1
	// Advance SP past the two popped values and align to 16 bytes
	LDI #8, R12
	ADD R12, R13
	LDI #-16, R12
	AND R12, R13
	// Call __mlibc_enter_thread(entry, arg)
	LDI64 __mlibc_enter_thread, R1
	MOVE R15, R14+2
	MOVE R1, R15
	// Should not return
	STOP

.section .note.GNU-stack,"",@progbits
