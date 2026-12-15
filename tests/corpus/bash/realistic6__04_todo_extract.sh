#!/bin/bash
# Extract TODO/FIXME markers from temp source files and count them per file
dir=$(mktemp -d)
cat > "$dir/a.py" <<'PY'
def f():
    # TODO: handle empty input
    return 1  # FIXME later
PY
cat > "$dir/b.c" <<'C'
/* nothing here */
int x; // TODO(bob) remove
C
printf 'plain text\nTODO without colon\n' > "$dir/notes.txt"

total=0
declare -A per_file=()
while IFS= read -r line; do
  file=${line%%:*}
  rest=${line#*:}
  rest=${rest#*:}
  base=${file##*/}
  per_file[$base]=$(( ${per_file[$base]:-0} + 1 ))
  total=$((total + 1))
  tag=$(printf '%s' "$rest" | grep -oE 'TODO|FIXME' | head -1)
  echo "${base}: [${tag:-?}] $(echo "$rest" | sed -E 's/^.*(TODO|FIXME)//; s/^[:( )]*//' | cut -c1-30)"
done < <(grep -n -E 'TODO|FIXME' "$dir"/* 2>/dev/null)

for k in "${!per_file[@]}"; do
  echo "$k=${per_file[$k]}"
done | sort
echo "total=$total"
rm -rf "$dir"
