#!/bin/bash
cnt=0
tmp=$(mktemp -d)
touch "$tmp/present"
[ -f "$tmp/present" ] && cnt=$((cnt+1)) || cnt=$((cnt-1))
[ -f "$tmp/absent" ] && cnt=$((cnt+10)) || cnt=$((cnt+100))
[ -d "$tmp" ] && [ -f "$tmp/present" ] && cnt=$((cnt*2))
echo "cnt=$cnt"
rm -rf "$tmp"
