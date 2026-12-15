text="the quick  brown fox the lazy dog the end"
count=0
for w in $text; do
  if [ "$w" = "the" ]; then count=$((count+1)); fi
done
echo "the appears $count times"
for w in $text; do echo "$w"; done | sort | uniq -c | sort -rn | head -3
