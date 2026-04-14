// SPDX-License-Identifier: MIT
//
// Compiler-rt style atomic builtins for Little64, implemented with
// the LLR/SCR (load-linked / store-conditional) instruction pair.
//
// LLR and SCR operate on aligned 8-byte (64-bit) words only.
// Sub-word atomics (1, 2, 4 bytes) read-modify-write the enclosing
// 8-byte word via masking.
//
// C calling convention (Little64):
//   R10=arg0, R9=arg1, R8=arg2, R7=arg3, R6=arg4, R5=arg5
//   R1 = return value
//   Callee-saved: R11 (FP), R13 (SP), R14 (LR)
//
// Memory orders are currently ignored — all operations act as
// sequentially consistent (full barriers). This is correct for a
// uniprocessor target and conservative for future SMP.
//
// SCR Z-flag semantics: Z=1 on success, Z=0 on failure.
// Only JUMP.Z exists (no JUMP.NZ), so we jump to success and
// fall through to retry on failure.

	.text

// ---------------------------------------------------------------------------
// void __atomic_store_1(uint8_t *ptr, uint8_t val, int memorder)
//   R10 = ptr, R9 = val, R8 = memorder (ignored)
// ---------------------------------------------------------------------------
	.globl	__atomic_store_1
	.type	__atomic_store_1, @function
__atomic_store_1:
	// Compute byte offset within 8-byte word
	MOVE	R10, R2			// R2 = ptr
	LDI	#7, R3
	AND	R3, R2			// R2 = byte_offset = ptr & 7
	SLLI	#3, R2			// R2 = bit_shift = byte_offset * 8

	// Compute aligned pointer: ptr - byte_offset
	MOVE	R10, R3			// R3 = ptr
	MOVE	R2, R4
	SRLI	#3, R4			// R4 = byte_offset
	SUB	R4, R3			// R3 = aligned_ptr

	// Build byte mask (0xFF << bit_shift)
	LDI	#0xFF, R5
	MOVE	R5, R6			// save 0xFF
	SLL	R2, R5			// R5 = mask = 0xFF << bit_shift

	// Position new value
	AND	R6, R9			// R9 = val & 0xFF
	SLL	R2, R9			// R9 = val << bit_shift

.Lstore1_retry:
	LLR	R3, R0			// R0 = MEM64[aligned_ptr]
	// Clear target byte: R0 = R0 ^ (R0 & mask)
	MOVE	R0, R1
	AND	R5, R1			// R1 = R0 & mask
	XOR	R1, R0			// R0 = R0 with target byte cleared
	OR	R9, R0			// R0 = R0 with new byte inserted
	SCR	R3, R0			// try store; Z=1 on success
	JUMP.Z	@.Lstore1_done
	JUMP	@.Lstore1_retry
.Lstore1_done:
	MOVE	R14, PC			// return
	.size	__atomic_store_1, . - __atomic_store_1

// ---------------------------------------------------------------------------
// uint8_t __atomic_load_1(const uint8_t *ptr, int memorder)
//   R10 = ptr, R9 = memorder (ignored)
//   Returns in R1
// ---------------------------------------------------------------------------
	.globl	__atomic_load_1
	.type	__atomic_load_1, @function
__atomic_load_1:
	// byte_offset = ptr & 7, bit_shift = byte_offset * 8
	MOVE	R10, R0
	LDI	#7, R1
	AND	R1, R0			// R0 = byte_offset
	SLLI	#3, R0			// R0 = bit_shift

	// aligned_ptr = ptr - byte_offset
	MOVE	R10, R2
	MOVE	R0, R3
	SRLI	#3, R3			// R3 = byte_offset
	SUB	R3, R2			// R2 = aligned_ptr

	// Load, shift, mask
	LOAD	[R2], R1		// R1 = MEM64[aligned_ptr]
	SRL	R0, R1			// R1 >>= bit_shift
	LDI	#0xFF, R0
	AND	R0, R1			// R1 = byte value
	MOVE	R14, PC			// return
	.size	__atomic_load_1, . - __atomic_load_1

// ---------------------------------------------------------------------------
// void __atomic_store_4(uint32_t *ptr, uint32_t val, int memorder)
//   R10 = ptr (4-byte aligned), R9 = val, R8 = memorder (ignored)
// ---------------------------------------------------------------------------
	.globl	__atomic_store_4
	.type	__atomic_store_4, @function
__atomic_store_4:
	// bit_shift = (ptr & 4) * 8 → 0 or 32
	MOVE	R10, R0
	LDI	#4, R1
	AND	R1, R0			// R0 = 0 or 4
	SLLI	#3, R0			// R0 = 0 or 32

	// aligned_ptr = ptr - (0 or 4)
	MOVE	R10, R2
	MOVE	R0, R3
	SRLI	#3, R3
	SUB	R3, R2			// R2 = aligned_ptr

	// Build 32-bit mask: 0xFFFFFFFF << bit_shift
	LDI	#0xFF, R5
	LDI.S1	#0xFF, R5
	LDI.S2	#0xFF, R5
	LDI.S3	#0xFF, R5		// R5 = 0x00000000FFFFFFFF
	MOVE	R5, R6			// R6 = save 0xFFFFFFFF for masking val
	SLL	R0, R5			// R5 = positioned mask

	// Position new value
	AND	R6, R9			// R9 = val & 0xFFFFFFFF
	SLL	R0, R9			// R9 = val << bit_shift

.Lstore4_retry:
	LLR	R2, R1			// R1 = MEM64[aligned_ptr]
	// Clear target word: R1 = R1 ^ (R1 & mask)
	MOVE	R1, R3
	AND	R5, R3			// R3 = R1 & mask
	XOR	R3, R1			// R1 with target word cleared
	OR	R9, R1			// R1 with new value inserted
	SCR	R2, R1			// try store
	JUMP.Z	@.Lstore4_done
	JUMP	@.Lstore4_retry
.Lstore4_done:
	MOVE	R14, PC			// return
	.size	__atomic_store_4, . - __atomic_store_4

// ---------------------------------------------------------------------------
// uint32_t __atomic_exchange_4(uint32_t *ptr, uint32_t val, int memorder)
//   R10 = ptr, R9 = val, R8 = memorder (ignored)
//   Returns old value in R1
// ---------------------------------------------------------------------------
	.globl	__atomic_exchange_4
	.type	__atomic_exchange_4, @function
__atomic_exchange_4:
	// bit_shift and aligned_ptr
	MOVE	R10, R0
	LDI	#4, R1
	AND	R1, R0			// R0 = 0 or 4
	SLLI	#3, R0			// R0 = bit_shift

	MOVE	R10, R2
	MOVE	R0, R3
	SRLI	#3, R3
	SUB	R3, R2			// R2 = aligned_ptr

	// mask and positioned value
	LDI	#0xFF, R5
	LDI.S1	#0xFF, R5
	LDI.S2	#0xFF, R5
	LDI.S3	#0xFF, R5		// R5 = 0xFFFFFFFF
	MOVE	R5, R6			// R6 = 0xFFFFFFFF (for extraction)
	SLL	R0, R5			// R5 = positioned mask

	AND	R6, R9			// R9 = val & 0xFFFFFFFF
	SLL	R0, R9			// R9 = val << bit_shift

.Lexch4_retry:
	LLR	R2, R1			// R1 = MEM64[aligned_ptr]
	MOVE	R1, R4			// R4 = save old value for return
	// Clear and insert
	MOVE	R1, R3
	AND	R5, R3			// R3 = old & mask
	XOR	R3, R1			// clear target word
	OR	R9, R1			// insert new value
	SCR	R2, R1			// try store
	JUMP.Z	@.Lexch4_done
	JUMP	@.Lexch4_retry
.Lexch4_done:
	// Extract old value
	SRL	R0, R4			// R4 >>= bit_shift
	AND	R6, R4			// R4 &= 0xFFFFFFFF
	MOVE	R4, R1			// R1 = return value
	MOVE	R14, PC			// return
	.size	__atomic_exchange_4, . - __atomic_exchange_4

// ---------------------------------------------------------------------------
// bool __atomic_compare_exchange_4(uint32_t *ptr, uint32_t *expected,
//                                  uint32_t desired, int success_order,
//                                  int failure_order)
//   R10 = ptr, R9 = expected_ptr, R8 = desired
//   R7 = success_order (ignored), R6 = failure_order (ignored)
//   Returns 1 (success) or 0 (failure) in R1
//   On failure, *expected is updated with the current value
// ---------------------------------------------------------------------------
	.globl	__atomic_compare_exchange_4
	.type	__atomic_compare_exchange_4, @function
__atomic_compare_exchange_4:
	// Load expected value from *expected_ptr
	WORD_LOAD [R9], R4		// R4 = *expected (32-bit, zero-extended)

	// Compute bit_shift and aligned_ptr
	MOVE	R10, R1
	LDI	#4, R3
	AND	R3, R1			// R1 = 0 or 4
	SLLI	#3, R1			// R1 = bit_shift

	MOVE	R10, R2
	MOVE	R1, R3
	SRLI	#3, R3
	SUB	R3, R2			// R2 = aligned_ptr

	// Build 32-bit mask
	LDI	#0xFF, R0
	LDI.S1	#0xFF, R0
	LDI.S2	#0xFF, R0
	LDI.S3	#0xFF, R0		// R0 = 0xFFFFFFFF

	// Position mask, expected, desired
	MOVE	R0, R5
	SLL	R1, R5			// R5 = positioned mask
	SLL	R1, R4			// R4 = expected << bit_shift
	AND	R0, R8			// R8 = desired & 0xFFFFFFFF
	SLL	R1, R8			// R8 = desired << bit_shift

.Lcmpxchg4_retry:
	LLR	R2, R3			// R3 = MEM64[aligned_ptr]
	MOVE	R3, R6			// R6 = full old value (save for failure)
	// Extract current word in position
	MOVE	R3, R7
	AND	R5, R7			// R7 = old & mask (current in position)
	// Compare with expected in position
	TEST	R4, R7			// flags = R7 - R4
	JUMP.Z	@.Lcmpxchg4_match	// Z=1 → equal

	// Mismatch — update *expected with current value and return 0
	SRL	R1, R6			// R6 >>= bit_shift
	LDI	#0xFF, R0
	LDI.S1	#0xFF, R0
	LDI.S2	#0xFF, R0
	LDI.S3	#0xFF, R0
	AND	R0, R6			// R6 = current 32-bit value
	WORD_STORE [R9], R6		// *expected = current
	LDI	#0, R1			// return 0
	MOVE	R14, PC

.Lcmpxchg4_match:
	// Match — insert desired value
	MOVE	R3, R7
	AND	R5, R7			// R7 = old & mask
	XOR	R7, R3			// clear target word
	OR	R8, R3			// insert desired
	SCR	R2, R3			// try store
	JUMP.Z	@.Lcmpxchg4_success
	JUMP	@.Lcmpxchg4_retry	// SC failed, retry entire operation

.Lcmpxchg4_success:
	LDI	#1, R1			// return 1
	MOVE	R14, PC
	.size	__atomic_compare_exchange_4, . - __atomic_compare_exchange_4

// ---------------------------------------------------------------------------
// uint32_t __atomic_load_4(const uint32_t *ptr, int memorder)
//   R10 = ptr, R9 = memorder (ignored)
//   Returns in R1
// ---------------------------------------------------------------------------
	.globl	__atomic_load_4
	.type	__atomic_load_4, @function
__atomic_load_4:
	// bit_shift = (ptr & 4) * 8 → 0 or 32
	MOVE	R10, R0
	LDI	#4, R1
	AND	R1, R0			// R0 = 0 or 4
	SLLI	#3, R0			// R0 = 0 or 32

	// aligned_ptr = ptr - (0 or 4)
	MOVE	R10, R2
	MOVE	R0, R3
	SRLI	#3, R3
	SUB	R3, R2			// R2 = aligned_ptr

	LOAD	[R2], R1		// R1 = MEM64[aligned_ptr]
	SRL	R0, R1			// R1 >>= bit_shift
	LDI	#0xFF, R0
	LDI.S1	#0xFF, R0
	LDI.S2	#0xFF, R0
	LDI.S3	#0xFF, R0		// R0 = 0xFFFFFFFF
	AND	R0, R1			// R1 = 32-bit value
	MOVE	R14, PC			// return
	.size	__atomic_load_4, . - __atomic_load_4

// ---------------------------------------------------------------------------
// uint32_t __atomic_fetch_add_4(uint32_t *ptr, uint32_t val, int memorder)
//   R10 = ptr, R9 = val, R8 = memorder (ignored)
//   Returns old value in R1
// ---------------------------------------------------------------------------
	.globl	__atomic_fetch_add_4
	.type	__atomic_fetch_add_4, @function
__atomic_fetch_add_4:
	// bit_shift and aligned_ptr
	MOVE	R10, R0
	LDI	#4, R1
	AND	R1, R0			// R0 = 0 or 4
	SLLI	#3, R0			// R0 = bit_shift

	MOVE	R10, R2
	MOVE	R0, R3
	SRLI	#3, R3
	SUB	R3, R2			// R2 = aligned_ptr

	// mask
	LDI	#0xFF, R5
	LDI.S1	#0xFF, R5
	LDI.S2	#0xFF, R5
	LDI.S3	#0xFF, R5		// R5 = 0xFFFFFFFF
	MOVE	R5, R6			// R6 = 0xFFFFFFFF (for extraction)
	SLL	R0, R5			// R5 = positioned mask

	AND	R6, R9			// R9 = val & 0xFFFFFFFF

.Lfadd4_retry:
	LLR	R2, R1			// R1 = MEM64[aligned_ptr]
	MOVE	R1, R4			// R4 = save old value
	// Extract current 32-bit value
	MOVE	R1, R3
	SRL	R0, R3			// R3 >>= bit_shift
	AND	R6, R3			// R3 = old 32-bit value
	// Compute new value = old + val
	ADD	R9, R3			// R3 = old + val (may overflow 32 bits)
	AND	R6, R3			// R3 = (old + val) & 0xFFFFFFFF
	SLL	R0, R3			// R3 = new positioned value
	// Clear old value and insert new
	MOVE	R1, R7
	AND	R5, R7			// R7 = old & mask
	XOR	R7, R1			// clear target word
	OR	R3, R1			// insert new value
	SCR	R2, R1			// try store
	JUMP.Z	@.Lfadd4_done
	JUMP	@.Lfadd4_retry
.Lfadd4_done:
	// Extract old value for return
	SRL	R0, R4			// R4 >>= bit_shift
	AND	R6, R4			// R4 = old 32-bit value
	MOVE	R4, R1			// R1 = return value
	MOVE	R14, PC			// return
	.size	__atomic_fetch_add_4, . - __atomic_fetch_add_4

// ---------------------------------------------------------------------------
// uint32_t __atomic_fetch_sub_4(uint32_t *ptr, uint32_t val, int memorder)
//   R10 = ptr, R9 = val, R8 = memorder (ignored)
//   Returns old value in R1
// ---------------------------------------------------------------------------
	.globl	__atomic_fetch_sub_4
	.type	__atomic_fetch_sub_4, @function
__atomic_fetch_sub_4:
	MOVE	R10, R0
	LDI	#4, R1
	AND	R1, R0
	SLLI	#3, R0

	MOVE	R10, R2
	MOVE	R0, R3
	SRLI	#3, R3
	SUB	R3, R2

	LDI	#0xFF, R5
	LDI.S1	#0xFF, R5
	LDI.S2	#0xFF, R5
	LDI.S3	#0xFF, R5
	MOVE	R5, R6
	SLL	R0, R5

	AND	R6, R9

.Lfsub4_retry:
	LLR	R2, R1
	MOVE	R1, R4			// save old
	MOVE	R1, R3
	SRL	R0, R3
	AND	R6, R3			// R3 = old 32-bit value
	SUB	R9, R3			// R3 = old - val
	AND	R6, R3
	SLL	R0, R3
	MOVE	R1, R7
	AND	R5, R7
	XOR	R7, R1
	OR	R3, R1
	SCR	R2, R1
	JUMP.Z	@.Lfsub4_done
	JUMP	@.Lfsub4_retry
.Lfsub4_done:
	SRL	R0, R4
	AND	R6, R4
	MOVE	R4, R1
	MOVE	R14, PC
	.size	__atomic_fetch_sub_4, . - __atomic_fetch_sub_4

// ---------------------------------------------------------------------------
// uint32_t __atomic_fetch_or_4(uint32_t *ptr, uint32_t val, int memorder)
//   R10 = ptr, R9 = val, R8 = memorder (ignored)
//   Returns old value in R1
// ---------------------------------------------------------------------------
	.globl	__atomic_fetch_or_4
	.type	__atomic_fetch_or_4, @function
__atomic_fetch_or_4:
	MOVE	R10, R0
	LDI	#4, R1
	AND	R1, R0
	SLLI	#3, R0

	MOVE	R10, R2
	MOVE	R0, R3
	SRLI	#3, R3
	SUB	R3, R2

	LDI	#0xFF, R6
	LDI.S1	#0xFF, R6
	LDI.S2	#0xFF, R6
	LDI.S3	#0xFF, R6		// R6 = 0xFFFFFFFF

	// Position val
	AND	R6, R9
	SLL	R0, R9			// R9 = val << bit_shift

.Lfor4_retry:
	LLR	R2, R1
	MOVE	R1, R4			// save old
	OR	R9, R1			// R1 |= positioned val
	SCR	R2, R1
	JUMP.Z	@.Lfor4_done
	JUMP	@.Lfor4_retry
.Lfor4_done:
	SRL	R0, R4
	AND	R6, R4
	MOVE	R4, R1
	MOVE	R14, PC
	.size	__atomic_fetch_or_4, . - __atomic_fetch_or_4

// ---------------------------------------------------------------------------
// void abort(void)
//   Emergency exit — used by ubsan/frigg panic paths in the dynamic linker.
//   Issues SYS_exit_group(127).
// ---------------------------------------------------------------------------
	.weak	abort
	.type	abort, @function
abort:
	LDI	#94, R4			// __NR_exit_group = 94
	LDI	#127, R10		// exit code 127
	SYSCALL
.Labort_spin:
	JUMP	@.Labort_spin		// unreachable, but just in case
	.size	abort, . - abort

.section .note.GNU-stack,"",@progbits
