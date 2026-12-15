#!/bin/bash
if read -t 1 -r line; then echo "got $line"; else echo "no input rc=$?"; fi
