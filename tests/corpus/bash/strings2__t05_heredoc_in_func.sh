#!/bin/bash
show() {
  local name=$1 n=$2
  cat <<END
Name: $name
Count: $n
Sum: $((n * 2))
Cmd: $(echo nested)
END
}
show alice 4
show "bob smith" 10
