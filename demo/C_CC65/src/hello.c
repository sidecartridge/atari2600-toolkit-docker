/*
 * Minimal Atari 2600 C example for the cc65 toolchain.
 * Cycles the background color as fast as the CPU allows; the result
 * is a (deliberately) rolling color pattern on screen. A stable
 * picture needs a proper display kernel, which is beyond a hello world.
 *
 * Build with: vcs2600 cl65 -t atari2600 (see the Makefile in this folder)
 */

#include <atari2600.h>

int main(void)
{
    unsigned char color = 0;

    while (1) {
        TIA.colubk = ++color;
    }

    return 0;
}
