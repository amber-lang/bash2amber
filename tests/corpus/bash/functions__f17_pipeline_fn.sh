#!/bin/bash
upper() {
  tr 'a-z' 'A-Z'
}
emit() {
  echo "first"
  echo "second"
}
emit | upper
printf 'abc\n' | upper
