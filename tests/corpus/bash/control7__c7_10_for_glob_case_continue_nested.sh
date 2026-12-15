#!/bin/bash
d=$(mktemp -d)
cd "$d" || exit 1
touch a.txt b.log c.txt d.md e.log
count=0
for f in *; do
  case "$f" in
    *.log)
      echo "log: $f"
      continue ;;
    *.txt)
      if [ "$f" = "c.txt" ]; then
        echo "skipping $f"
        continue
      fi
      ;;
  esac
  count=$((count + 1))
  echo "kept $f"
done
echo "count=$count"
cd / && rm -rf "$d"
