#!/bin/bash
result=$(ls /nonexistent_dir_xyz 2>&1 | head -n 1 | wc -c)
echo "len nonzero: $([ "$result" -gt 0 ] && echo yes || echo no)"
out=$(echo visible; echo hidden >&2 2>/dev/null)
echo "out=[$out]"
