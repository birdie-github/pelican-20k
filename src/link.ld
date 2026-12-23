ENTRY(_start)
PHDRS { interp PT_INTERP; all PT_LOAD FILEHDR PHDRS FLAGS(7); dyn PT_DYNAMIC; }
SECTIONS {
  . = 0x400000 + SIZEOF_HEADERS;
  .interp : { *(.interp) } :all :interp
  .dynamic : { *(.dynamic) } :all :dyn
  .got : { GOT0 = .; *(.got) }
  .got.plt : { *(.got.plt) } :all
  .data : { *(.data*) }
  .text : { *(.text*) }
  .rodata : { *(.rodata*) }
  .shz : { *(.shz) }
  .dynsym : { *(.dynsym) }
  .dynstr : { *(.dynstr) }
  .rela.dyn : { *(.rela.*) }
  .hash : { *(.hash) }
  .gnu.version : { *(.gnu.version) }
  .gnu.version_r : { *(.gnu.version_r) }
  .bss : { *(.bss* COMMON) }
  /DISCARD/ : { *(.comment) *(.note*) *(.gnu.hash) *(.eh_frame*) }
}
