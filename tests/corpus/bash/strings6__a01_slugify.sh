#!/bin/bash
slugify() {
  local s="$1"
  s="${s,,}"
  s="${s// /-}"
  s="${s//[^a-z0-9-]/}"
  while [[ "$s" == *--* ]]; do s="${s//--/-}"; done
  echo "$s"
}
slugify "Hello World  From Bash!"
slugify "  Multiple   Spaces--and_Symbols?? "
