#pragma once

#include <stdint.h>
#include <mlibc/tcb.hpp>
#include <bits/ensure.h>

namespace mlibc {

inline Tcb *get_current_tcb() {
	// On Little64, the TCB is below the thread pointer (variant I TLS).
	// TP is accessed via the LSR instruction reading special register 0x8000.
	uintptr_t tp;
	asm volatile ("LSR %0, %0" : "=r"(tp) : "0"((uintptr_t)0x8000));
	auto tcb = reinterpret_cast<Tcb *>(tp - sizeof(Tcb));
	__ensure(tcb == tcb->selfPointer);
	return tcb;
}

inline uintptr_t get_sp() {
	uintptr_t sp;
	asm volatile ("MOVE R13, %0" : "=r"(sp));
	return sp;
}

} // namespace mlibc
