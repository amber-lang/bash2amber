#!/bin/bash
state=start
out=""
inputs="a b c x d e"
for tok in $inputs; do
  case $state in
    start)
      if [ "$tok" = a ]; then state=mid; else state=start; fi ;;
    mid)
      case $tok in
        b) state=mid2 ;;
        x) state=err ;;
        *) state=start ;;
      esac ;;
    mid2)
      if [ "$tok" = c ]; then state=done; else state=start; fi ;;
    err)
      out="$out E"; break ;;
  esac
  out="$out $state"
done
echo "final=$state out=[$out]"
exit 0
