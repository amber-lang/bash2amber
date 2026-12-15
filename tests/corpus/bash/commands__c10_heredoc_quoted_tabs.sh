#!/bin/bash
name="World"
cat <<'EOF_RAW'
Raw $name and $(echo no)
EOF_RAW
cat <<-EOT
	indented $name
	second line
	EOT
