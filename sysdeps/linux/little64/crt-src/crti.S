// crti.S — Little64 .init/.fini section prologues

.section .init,"ax",@progbits
.global _init
.type _init, @function
_init:
	PUSH R14

.section .fini,"ax",@progbits
.global _fini
.type _fini, @function
_fini:
	PUSH R14
