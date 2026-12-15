#!/bin/bash
printf '%b|%s\n' 'a\tb\nc' 'raw\tx'
printf '%b' 'no-newline'; echo
v='\x41\x42'
printf '%b\n' "$v"
printf '%q\n' "it's here" 'a$b' ''
