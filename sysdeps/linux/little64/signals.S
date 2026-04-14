// signals.S — Little64 signal return stubs
//
// These are called by the kernel's signal delivery mechanism to perform
// rt_sigreturn. The kernel embeds the return address to one of these
// stubs in the signal frame's LR slot.

.section .text

.global __mlibc_signal_restore
.type __mlibc_signal_restore, @function
__mlibc_signal_restore:
.global __mlibc_signal_restore_rt
.type __mlibc_signal_restore_rt, @function
__mlibc_signal_restore_rt:
	// __NR_rt_sigreturn = 139
	LDI #139, R4
	SYSCALL

.section .note.GNU-stack,"",@progbits
