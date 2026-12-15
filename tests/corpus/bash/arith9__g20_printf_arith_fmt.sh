#!/bin/bash
total=$(( 1234 * 5 ))
printf '%d items at %5.1f\n' "$total" 3
printf '%-8d|%08.3f|\n' $(( total / 7 )) 2
printf '%x %o %X\n' $(( total )) $(( total )) $(( total ))
