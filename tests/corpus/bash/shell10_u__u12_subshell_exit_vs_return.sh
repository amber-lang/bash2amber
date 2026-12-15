#!/bin/bash
f() { ( exit 7 ); echo "in f: $?"; return 2; }
f; echo "rc=$?"
out=$( (echo partial; exit 3) )
echo "out=$out rc=$?"
