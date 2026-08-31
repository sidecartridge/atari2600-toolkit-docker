/*
 * Minimal Atari 2600 C example for the LLVM-MOS toolchain (4K target).
 * Cycles the background color as fast as the CPU allows; the result
 * is a (deliberately) rolling color pattern on screen. A stable
 * picture needs a proper display kernel, which is beyond a hello world.
 *
 * Build with: vcs2600 mos-atari2600-4k-clang (see the Makefile in this folder)
 * Note: the LLVM-MOS toolchain is only available in the x86_64 image.
 */

#include <atari2600.h>

int main(void)
{
    unsigned char color = 0;

    for (;;) {
        TIA.colubk = ++color;
    }

    return 0;
}
