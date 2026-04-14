// runtime.S — Little64 PLT relocate stub (lazy binding)

.global pltRelocateStub
pltRelocateStub:
	STOP // TODO: implement lazy PLT resolution

.section .note.GNU-stack,"",@progbits
