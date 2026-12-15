#!/bin/bash
handle() { echo "handler got status $1" >&2; echo "fallback"; }
lookup() {
  case $1 in
    alpha) echo "A1" ;;
    beta) echo "B2" ;;
    *) return 4 ;;
  esac
}
for k in alpha gamma beta; do
  out=$(lookup "$k") || out=$(handle $?)
  echo "$k => $out"
done
val=$(lookup zeta) || echo "failed with $?"
echo "val='$val'"
