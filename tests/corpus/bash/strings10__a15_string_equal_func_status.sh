#!/bin/bash
same() { [ "$1" = "$2" ]; }
if same "abc" "abc"; then echo "yes1"; fi
if same "abc" "ABC"; then echo "yes2"; else echo "no2"; fi
same "x" "y"
echo "status=$?"
