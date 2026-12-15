#!/bin/bash
h="ff"
echo $((16#$h)) $((8#17)) $((2#1010))
printf '%o %X %x\n' 64 255 4096
printf '%c%c\n' 65 66
