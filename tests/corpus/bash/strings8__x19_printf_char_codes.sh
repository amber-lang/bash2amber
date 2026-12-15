#!/bin/bash
printf -v hex '%x %X %o' 255 255 8
echo "$hex"
printf '%c%c%c\n' 72 105 33
printf '%08.3f|%+d|%e\n' 3.14159 5 1234.5
