input="one two three"
while read -r w; do
  echo "word: $w"
done <<< "$input"
count=$(wc -w <<< "$input")
echo "wc=$count"
cat <<< "done here"
