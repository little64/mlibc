// crtn.S — Little64 .init/.fini section epilogues

.section .init,"ax",@progbits
	POP R14
	MOVE R14, PC

.section .fini,"ax",@progbits
	POP R14
	MOVE R14, PC
