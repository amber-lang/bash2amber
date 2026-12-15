#!/bin/bash
f() { printf 'a\nb\n' | while read -r l; do [ "$l" = b ] && return 4; done; return 0; }
f; echo "f=$?"
g() { false | true; }
g; echo "g=$?"
h() { ! grep -q z <<< abc; }
h; echo "h=$?"
