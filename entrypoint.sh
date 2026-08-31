#!/bin/bash
set -e

if [ $# -eq 0 ]; then
  VERSION=$(cat /etc/atari2600-toolkit-version 2>/dev/null || echo "unknown")
  cat <<EOF
Atari 2600 development toolkit docker image (version ${VERSION})

Usage: vcs2600 <command> [arguments...]

Available tools:
  dasm                      DASM 6502 macro assembler
                            (vcs.h / macro.h in /usr/local/share/dasm/machines/atari2600)
  ftohex                    DASM raw binary to Intel hex converter
  distella                  DiStella Atari 2600 ROM disassembler
  cc65 cl65 ca65 ld65 da65  cc65 C toolchain (use -t atari2600)
  mos-atari2600-4k-clang    LLVM-MOS C/C++ toolchain, 4K cartridge target (x86_64 image only)
  mos-atari2600-3e-clang    LLVM-MOS C/C++ toolchain, 3E bankswitched target (x86_64 image only)
  bb                        batari Basic compiler (alias of 2600basic.native.sh)
  python                    Python 3 for asset conversion and helper scripts
  bash                      Interactive shell inside the container

Examples:
  vcs2600 dasm src/main.asm -I/usr/local/share/dasm/machines/atari2600 -f3 -obuild/game.bin
  vcs2600 cl65 -t atari2600 -o build/game.a26 src/main.c
  vcs2600 mos-atari2600-4k-clang -Os -o build/game.bin src/main.c
  vcs2600 bb game.bas
  vcs2600 distella -pafs build/game.bin
EOF
  exit 0
fi

case "$1" in

  shell|bash)
    shift
    exec /bin/bash "$@"
    ;;

  bb|2600bas)
    shift
    exec 2600basic.native.sh "$@"
    ;;

  *)
    exec "$@"
    ;;
esac
