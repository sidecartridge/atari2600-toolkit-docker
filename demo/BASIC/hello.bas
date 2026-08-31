 rem ---------------------------------------------------------------
 rem Minimal batari Basic example: move a sprite with the joystick.
 rem Build with: vcs2600 bb hello.bas (see the Makefile in this folder)
 rem The compiled ROM will be written to hello.bas.bin
 rem ---------------------------------------------------------------

 player0x = 76 : player0y = 45
 COLUP0 = 28
 COLUBK = 0

 player0:
 %00111100
 %01000010
 %10100101
 %10000001
 %10100101
 %10011001
 %01000010
 %00111100
end

main
 if joy0left then player0x = player0x - 1
 if joy0right then player0x = player0x + 1
 if joy0up then player0y = player0y - 1
 if joy0down then player0y = player0y + 1
 drawscreen
 goto main
