#!/bin/bash
if out=$(printf 'line1\nline2\n' | wc -l); then
  echo "lines:$out"
fi
if val=$(false); then echo "bad"; else echo "failed val=[$val]"; fi
if name=$(echo bob) && [ "$name" = bob ]; then echo "name=$name"; fi
if ! res=$(ls /nonexistent_zz 2>/dev/null); then echo "res=[$res]"; fi
