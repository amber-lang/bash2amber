#!/bin/bash
f() { ( exit 5 ); return $?; }
f; echo "f=$?"
g() { false || return 2; }
g; echo "g=$?"
h() { [ 1 -eq 2 ] && return 0; }
h; echo "h=$?"
exit $((3 + 4))
