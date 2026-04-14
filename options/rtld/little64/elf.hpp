#pragma once

#include <elf.h>

// Little64 ELF machine type — not in glibc's elf.h yet
#ifndef EM_LITTLE64
#define EM_LITTLE64 0x4C36
#endif

#define ELF_CLASS ELFCLASS64
#define ELF_MACHINE EM_LITTLE64

using elf_ehdr = Elf64_Ehdr;
using elf_phdr = Elf64_Phdr;
using elf_dyn = Elf64_Dyn;
using elf_rel = Elf64_Rel;
using elf_rela = Elf64_Rela;
using elf_relr = Elf64_Relr;
using elf_sym = Elf64_Sym;
using elf_addr = Elf64_Addr;

using elf_info = Elf64_Xword;
using elf_addend = Elf64_Sxword;

using elf_version = Elf64_Half;
using elf_verdef = Elf64_Verdef;
using elf_verdaux = Elf64_Verdaux;
using elf_verneed = Elf64_Verneed;
using elf_vernaux = Elf64_Vernaux;

#define ELF_R_SYM ELF64_R_SYM
#define ELF_R_TYPE ELF64_R_TYPE
#define ELF_ST_BIND ELF64_ST_BIND
#define ELF_ST_TYPE ELF64_ST_TYPE

// Little64 relocation types (from LLVM ELFRelocs/Little64.def)
#define R_LITTLE64_NONE         0
#define R_LITTLE64_ABS64        1
#define R_LITTLE64_ABS32        2
#define R_LITTLE64_PCREL6       3
#define R_LITTLE64_PCREL10      4
#define R_LITTLE64_PCREL13      5
#define R_LITTLE64_RELATIVE     6
#define R_LITTLE64_COPY         7
#define R_LITTLE64_JUMP_SLOT    8
#define R_LITTLE64_GLOB_DAT     9
#define R_LITTLE64_GOT64        10
#define R_LITTLE64_TLS_DTPMOD64 11
#define R_LITTLE64_TLS_DTPREL64 12
#define R_LITTLE64_TLS_TPREL64  13
#define R_LITTLE64_IRELATIVE    14

#define R_NONE R_LITTLE64_NONE
#define R_JUMP_SLOT R_LITTLE64_JUMP_SLOT
#define R_ABSOLUTE R_LITTLE64_ABS64
#define R_GLOB_DAT R_LITTLE64_GLOB_DAT
#define R_RELATIVE R_LITTLE64_RELATIVE
#define R_IRELATIVE R_LITTLE64_IRELATIVE
#define R_COPY R_LITTLE64_COPY
#define R_TLS_DTPMOD R_LITTLE64_TLS_DTPMOD64
#define R_TLS_DTPREL R_LITTLE64_TLS_DTPREL64
#define R_TLS_TPREL R_LITTLE64_TLS_TPREL64

#define TP_TCB_OFFSET 0
