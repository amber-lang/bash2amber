#!/bin/bash
name="World"
f="${TMPDIR:-/tmp}/x.$$"
cat > "$f" <<EOF
Hello $name
Literal: \$name
Cmd: $(echo nested "$name")
EOF
cat "$f"; rm -f "$f"
