#!/bin/bash
greet() {
  local who="$1"
  echo "Hello, $who!"
}
msg=$(greet "World")
echo "[$msg]"
upper=$(echo "$msg" | tr a-z A-Z)
echo "$upper"
nested=$(greet "$(greet inner)")
echo "$nested"
