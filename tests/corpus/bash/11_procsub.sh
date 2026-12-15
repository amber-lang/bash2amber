while read -r l; do
  echo "line $l"
done < <(printf 'a\nb\n')
