; PELICAN unpacker: ELF64 header, context-mixing decoder and memfd launcher. Needs only the kernel.
;
; For every bit, 16 hashed byte-contexts look up a pair of counts (n0,n1). Each votes ln((n1+d)/(n0+d)),
; an online-trained mixer weighs the votes, and an arithmetic decoder turns the odds into the bit.
; ln is 12 square roots, exp is 12 squarings: IEEE-exact, so every x86-64 CPU decodes the same bytes.
bits 64
%include "param.inc"
BASE  equ 0x400000
org BASE
  db 0x7f,"ELF",2,1,1,0
kD: dq D_                               ; e_ident padding    = count bias
  dw 2,62
  dd 1
  dq _start
  dq phdr-BASE
kL: dq L_                               ; e_shoff (ignored)  = -learning rate
kM: dd PMUL                             ; e_flags (ignored)  = hash multiplier
  dw 64,56
phdr:                                   ; program header overlaps the ELF header's last 8 bytes
  dd 1, 7                               ; e_phnum = 1 = PT_LOAD; RWX
zero:
  dq 0, BASE
kW: dq W_                               ; p_paddr (ignored)  = initial weight
  dq fend-BASE, 0x10000000-BASE
masks:
  db MASKS                              ; p_align (ignored) onwards = context byte masks
WTS  equ 0x500000                       ; double[32][512]: per context, by last byte and by partial byte
OBUF equ 0x600000
K    equ zero                           ; constants are all within disp8 of here

_start:
  mov edi, OBUF
  mov ebp, K
  lea esi, [rbp+masks-K]
  mov ebx, WTS
  mov r15d, src
  push 1
  pop r13                               ; range = 1, code (r14) = 0: the kernel zeroed it
.byte:
  cmp edi, OBUF+PSEG
  jne .same
  bts ebx, 16                           ; machine code is over, shader text begins: other contexts
  add esi, 16
.same:
  push 1
  pop rcx
  cvtsi2sd xmm7, ecx                    ; 1.0
  inc ch                                ; cl = partial byte with sentinel, ch = "second weight set"
  movzx r9d, byte [rdi-1]               ; weight sets: by last byte,
  movzx r10d, byte [rdi-2]              ; by the one before,
  bts r10d, 14                          ; and by the partial byte
.bit:
  mov eax, r13d
  shr eax, 24
  jnz .full
  shl r13d, 8
  shl r14d, 8
  mov r14b, [r15]
  inc r15d
  jmp .bit
.full:
  movaps xmm0, xmm7
.mix:                                   ; loop counter = bits 12..15 of the weight pointer
  movzx eax, byte [rsi]
  inc esi
  mov edx, ebx
  mov r8, [rdi-8]
  bswap r8
.hash:
  shr eax, 1
  jnc .skip
  xor dl, r8b
  imul edx, [rbp+kM-K]
  rol edx, 9
.skip:
  shr r8, 8
  test eax, eax
  jnz .hash
  xor edx, ecx
  imul edx, [rbp+kM-K]
  shr edx, 5
  bts edx, 27                           ; count table at 0x8000000; the pair is {p, p^1}
  push rdx
  mov al, [rdx]
  cvtsi2sd xmm2, eax
  addsd xmm2, [rbp+kD-K]
  xor edx, 1
  mov al, [rdx]
  cvtsi2sd xmm1, eax
  addsd xmm1, [rbp+kD-K]
  divsd xmm1, xmm2
  mov al, 12
.ln:
  sqrtsd xmm1, xmm1
  dec eax
  jnz .ln
  subsd xmm1, xmm7
  push rax
  movsd [rsp], xmm1
  movsd xmm2, [rbx+r9*8]
  addsd xmm2, [rbx+rcx*8]
  addsd xmm2, [rbx+r10*8]
  addsd xmm2, [rbp+kW-K]
  mulsd xmm2, xmm1
  addsd xmm0, xmm2
  add bh, 16
  jnz .mix
  mov al, 12
.exp:
  mulsd xmm0, xmm0
  dec eax
  jnz .exp
  movaps xmm2, xmm0
  addsd xmm2, xmm7
  divsd xmm0, xmm2                      ; p = S/(S+1)
  lea eax, [r13-2]
  cvtsi2sd xmm1, rax
  mulsd xmm1, xmm0
  cvttsd2si rax, xmm1
  inc eax                               ; 1 <= bound < range
  cmp r14d, eax
  sbb edx, edx                          ; -bit
  jb .one
  sub r14d, eax
  sub eax, r13d
  neg eax
.one:
  xchg r13d, eax
  cvtsi2sd xmm1, edx
  addsd xmm0, xmm1
  mulsd xmm0, [rbp+kL-K]                ; (p-bit) * -rate
  neg edx
  xchg eax, edx
.upd:
  dec esi
  sub bh, 16
  movsd xmm1, [rsp]
  pop rdx
  pop rdx
  mulsd xmm1, xmm0
  movaps xmm2, xmm1
  addsd xmm2, [rbx+r9*8]
  movsd [rbx+r9*8], xmm2
  movaps xmm2, xmm1
  addsd xmm2, [rbx+r10*8]
  movsd [rbx+r10*8], xmm2
  addsd xmm1, [rbx+rcx*8]
  movsd [rbx+rcx*8], xmm1
  xor edx, eax
  inc byte [rdx]
  jnz .c1
  dec byte [rdx]
.c1:
  xor edx, 1
  cmp byte [rdx], 2
  jbe .c2
  shr byte [rdx], 3
  add byte [rdx], 2
.c2:
  test bh, bh
  jnz .upd
  shr eax, 1
  adc cl, cl                            ; sentinel falls out after 8 bits
  jnc .bit
  xchg eax, ecx
  stosb
  cmp edi, OBUF+LEN
  jnz .byte

  mov eax, 319                          ; memfd_create("", 0)
  mov edi, ebp
  xor esi, esi
  syscall
  xchg edi, eax
  push 1                                ; write(fd, OBUF, LEN)
  pop rax
  mov esi, OBUF
  mov edx, ebx                          ; "at least LEN": trailing zeros are harmless
  syscall
  mov eax, 322                          ; execveat(fd, "", argv, envp, AT_EMPTY_PATH)
  xchg esi, ebp
  pop rcx
  mov rdx, rsp
  lea r10, [rdx+rcx*8+8]
  mov r8d, 0x1000
  syscall
src: incbin "payload.cm"
fend:
