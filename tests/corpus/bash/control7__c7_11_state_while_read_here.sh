#!/bin/bash
mode=idle
depth=0
while IFS= read -r line; do
  case "$mode:$line" in
    idle:BEGIN*)
      mode=body; depth=0 ;;
    body:OPEN)
      depth=$((depth + 1)) ;;
    body:CLOSE)
      if [ "$depth" -eq 0 ]; then
        mode=idle
      else
        depth=$((depth - 1))
      fi ;;
    body:END)
      mode=done; break ;;
    *)
      echo "ignored [$mode] $line" ;;
  esac
  echo "after [$line] mode=$mode depth=$depth"
done <<'IN'
junk
BEGIN one
OPEN
CLOSE
CLOSE
BEGIN two
OPEN
END
tail
IN
echo "mode=$mode depth=$depth"
