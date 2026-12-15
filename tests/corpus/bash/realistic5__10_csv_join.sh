#!/bin/bash
# Join two CSV files on their first column (inner join, sorted)
work=$(mktemp -d)
cat > "$work/users.csv" <<'CSV'
id,name,team
3,carol,ops
1,alice,dev
2,bob,dev
5,erin,qa
CSV
cat > "$work/scores.csv" <<'CSV'
id,score
1,91
2,78
4,66
3,85
CSV

declare -A score_of
{ read -r _; while IFS=, read -r id score; do
    score_of[$id]=$score
  done; } < "$work/scores.csv"

{ read -r header; echo "$header,score"; } < "$work/users.csv"
tail -n +2 "$work/users.csv" | sort -t, -k1,1n | while IFS=, read -r id name team; do
  if [[ -n ${score_of[$id]+x} ]]; then
    printf '%s,%s,%s,%s\n' "$id" "$name" "$team" "${score_of[$id]}"
  else
    printf '%s,%s,%s,-\n' "$id" "$name" "$team" >&2
  fi
done

echo "scores without user: $(( $(wc -l < "$work/scores.csv") - 1 - 3 ))"
rm -rf "$work"
