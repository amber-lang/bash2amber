#!/bin/bash
for tag in alpha beta; do
  case $tag in
    alpha)
      k=0
      while :; do
        k=$((k+1))
        [ $k -ge 3 ] && break
      done
      echo "alpha k=$k"
      ;;
    beta)
      while read -r w; do
        [ "$w" = stop ] && break
        echo "beta:$w"
      done <<'IN'
one
stop
two
IN
      echo "beta done"
      ;;
  esac
done
