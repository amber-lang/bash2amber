#!/bin/bash
gen() { echo "x"; return 4; }
wrap() { gen | tr x y; return "${PIPESTATUS[0]}"; }
wrap
echo "rc=$?"
