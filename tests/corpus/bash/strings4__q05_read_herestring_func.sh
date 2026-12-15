#!/bin/bash
parse() {
  local a b rest
  read -r a b rest <<< "$1"
  echo "a=[$a] b=[$b] rest=[$rest]"
}
parse "one two three four"
parse "  solo  "
parse ""
