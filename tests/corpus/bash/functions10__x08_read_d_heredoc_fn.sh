#!/bin/bash
read_block() {
    local line block=""
    while IFS= read -r line; do
        block+="[$line]"
    done
    printf '%s' "$block"
}
result=$(read_block <<'EOT'
first line
second line
EOT
)
echo "$result"
