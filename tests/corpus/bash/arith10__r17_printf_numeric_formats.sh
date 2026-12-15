#!/bin/bash
printf '%d %d\n' "'A" "'z"
printf '%5.2f|%-6d|%+.1e\n' 3 42 12345
printf '%x %o %X %#x\n' 255 8 255 255
printf '%05.1f %s\n' 2.5 $((2*3))
