#!/bin/bash
printf 'ABCDEFGH' | dd bs=1 skip=2 count=3 2>/dev/null; echo
printf '\x00\x01\xff' | od -An -tx1 | tr -s ' '
printf 'hi' | od -An -c | tr -s ' '
