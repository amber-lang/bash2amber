#!/bin/bash
echo $((0x1F)) $((010)) $((2#1011)) $((8#17)) $((036))
n=0xff
echo $((n + 1)) $((16#$(printf 'ff')))
printf '%d %i %o %x %X\n' 0x10 010 64 255 255
