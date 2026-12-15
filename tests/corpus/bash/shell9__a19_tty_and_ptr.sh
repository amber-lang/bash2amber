#!/bin/bash
if [[ -t 0 ]]; then echo "tty"; else echo "notty"; fi
if read -t 0; then echo "readable"; else echo "nothing"; fi
[[ -t 1 ]] || echo "stdout-not-tty"
