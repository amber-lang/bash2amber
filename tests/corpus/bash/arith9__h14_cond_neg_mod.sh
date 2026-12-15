#!/bin/bash
n=-4
if (( n % 2 == 0 )); then echo "even"; fi
if (( n < 0 && -n > 3 )); then echo "neg big"; fi
