#!/bin/bash
tokens=(one two END three)
pos=0
tok=""
next_token() {
  tok=${tokens[$pos]}
  pos=$((pos + 1))
}
while next_token; [ "$tok" != END ]; do
  echo "seen $tok at pos $pos"
  if (( pos > 10 )); then break; fi
done
echo "stopped at $pos"
