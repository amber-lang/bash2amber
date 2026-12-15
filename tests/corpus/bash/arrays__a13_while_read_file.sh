tmp=$(mktemp)
cat > "$tmp" <<'DATA'
name,score
ann,90
ben,72
cy,85
DATA
total=0
n=0
while IFS=, read -r name score; do
  [ "$name" = "name" ] && continue
  echo "$name scored $score"
  total=$((total + score))
  n=$((n + 1))
done < "$tmp"
echo "avg: $((total / n))"
rm -f "$tmp"
