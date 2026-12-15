#!/bin/bash
key=needle
data="hay needle stack
other line"
if printf '%s\n' "$data" | grep -q "$key"; then
  echo "found $key"
else
  echo "missing $key"
fi
if printf '%s\n' "$data" | grep -q zzz; then echo yes; else echo "no zzz"; fi
