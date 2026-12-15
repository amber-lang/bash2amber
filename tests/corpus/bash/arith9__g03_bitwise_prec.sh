#!/bin/bash
echo $(( 5 & 3 | 8 ^ 1 ))
echo $(( 1 | 2 & 3 ))
echo $(( 1 << 2 + 1 ))
echo $(( 16 >> 1 << 2 ))
echo $(( 6 ^ 3 & 5 ))
