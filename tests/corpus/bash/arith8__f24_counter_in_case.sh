#!/bin/bash
hits=0 misses=0
for w in apple 42 pear 7 kiwi; do
  case $w in
    [0-9]*) hits=$((hits + 1)) ;;
    *) misses=$((misses + 1)) ;;
  esac
done
echo "hits=$hits misses=$misses"
score=$(( hits * 100 + misses ))
echo "score=$score"
