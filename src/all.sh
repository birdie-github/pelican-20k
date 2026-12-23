#!/bin/bash
# all.sh ITERS SEED : gen, build, pack, assemble
python3 score.py
python3 gen.py | grep -E 'NOT|blob'; ./build.sh a.elf $(cat flags.txt) 2>&1 | grep -v RWX
S=$(python3 -c "print(open('a.elf','rb').read().index(open('sh.bin','rb').read()))")
./cm a.elf $S $1 $2 | tail -2; nasm -f bin stub.asm -o tiny && chmod +x tiny && ls -l tiny payload.cm | awk '{print $5,$9}'
