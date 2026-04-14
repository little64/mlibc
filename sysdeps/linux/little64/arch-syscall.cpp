#include <sys/syscall.h>
#include <bits/syscall.h>

using sc_word_t = __sc_word_t;

// Little64 syscall ABI:
//   R4          = syscall number
//   R10         = arg0
//   R9          = arg1
//   R8          = arg2
//   R7          = arg3
//   R6          = arg4
//   R5          = arg5
//   R1          = return value
//   Instruction = SYSCALL

sc_word_t __do_syscall0(long sc) {
	register long sc_reg asm("r4") = sc;
	register sc_word_t ret asm("r1");
	asm volatile ("SYSCALL" : "=r"(ret) : "r"(sc_reg) : "memory", "r2");
	return ret;
}

sc_word_t __do_syscall1(long sc,
		sc_word_t arg1) {
	register long sc_reg asm("r4") = sc;
	register sc_word_t arg1_reg asm("r10") = arg1;
	register sc_word_t ret asm("r1");
	asm volatile ("SYSCALL" : "=r"(ret) :
			"r"(sc_reg),
			"r"(arg1_reg)
			: "memory", "r2");
	return ret;
}

sc_word_t __do_syscall2(long sc,
		sc_word_t arg1, sc_word_t arg2) {
	register long sc_reg asm("r4") = sc;
	register sc_word_t arg1_reg asm("r10") = arg1;
	register sc_word_t arg2_reg asm("r9") = arg2;
	register sc_word_t ret asm("r1");
	asm volatile ("SYSCALL" : "=r"(ret) :
			"r"(sc_reg),
			"r"(arg1_reg),
			"r"(arg2_reg)
			: "memory");
	return ret;
}

sc_word_t __do_syscall3(long sc,
		sc_word_t arg1, sc_word_t arg2, sc_word_t arg3) {
	register long sc_reg asm("r4") = sc;
	register sc_word_t arg1_reg asm("r10") = arg1;
	register sc_word_t arg2_reg asm("r9") = arg2;
	register sc_word_t arg3_reg asm("r8") = arg3;
	register sc_word_t ret asm("r1");
	asm volatile ("SYSCALL" : "=r"(ret) :
			"r"(sc_reg),
			"r"(arg1_reg),
			"r"(arg2_reg),
			"r"(arg3_reg)
			: "memory");
	return ret;
}

sc_word_t __do_syscall4(long sc,
		sc_word_t arg1, sc_word_t arg2, sc_word_t arg3,
		sc_word_t arg4) {
	register long sc_reg asm("r4") = sc;
	register sc_word_t arg1_reg asm("r10") = arg1;
	register sc_word_t arg2_reg asm("r9") = arg2;
	register sc_word_t arg3_reg asm("r8") = arg3;
	register sc_word_t arg4_reg asm("r7") = arg4;
	register sc_word_t ret asm("r1");
	asm volatile ("SYSCALL" : "=r"(ret) :
			"r"(sc_reg),
			"r"(arg1_reg),
			"r"(arg2_reg),
			"r"(arg3_reg),
			"r"(arg4_reg)
			: "memory");
	return ret;
}

sc_word_t __do_syscall5(long sc,
		sc_word_t arg1, sc_word_t arg2, sc_word_t arg3,
		sc_word_t arg4, sc_word_t arg5) {
	register long sc_reg asm("r4") = sc;
	register sc_word_t arg1_reg asm("r10") = arg1;
	register sc_word_t arg2_reg asm("r9") = arg2;
	register sc_word_t arg3_reg asm("r8") = arg3;
	register sc_word_t arg4_reg asm("r7") = arg4;
	register sc_word_t arg5_reg asm("r6") = arg5;
	register sc_word_t ret asm("r1");
	asm volatile ("SYSCALL" : "=r"(ret) :
			"r"(sc_reg),
			"r"(arg1_reg),
			"r"(arg2_reg),
			"r"(arg3_reg),
			"r"(arg4_reg),
			"r"(arg5_reg)
			: "memory");
	return ret;
}

sc_word_t __do_syscall6(long sc,
		sc_word_t arg1, sc_word_t arg2, sc_word_t arg3,
		sc_word_t arg4, sc_word_t arg5, sc_word_t arg6) {
	register long sc_reg asm("r4") = sc;
	register sc_word_t arg1_reg asm("r10") = arg1;
	register sc_word_t arg2_reg asm("r9") = arg2;
	register sc_word_t arg3_reg asm("r8") = arg3;
	register sc_word_t arg4_reg asm("r7") = arg4;
	register sc_word_t arg5_reg asm("r6") = arg5;
	register sc_word_t arg6_reg asm("r5") = arg6;
	register sc_word_t ret asm("r1");
	asm volatile ("SYSCALL" : "=r"(ret) :
			"r"(sc_reg),
			"r"(arg1_reg),
			"r"(arg2_reg),
			"r"(arg3_reg),
			"r"(arg4_reg),
			"r"(arg5_reg),
			"r"(arg6_reg)
			: "memory");
	return ret;
}
