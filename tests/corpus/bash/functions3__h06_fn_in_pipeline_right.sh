#!/bin/bash
upper() {
  tr 'a-z' 'A-Z'
}
count_lines() {
  wc -l | tr -d ' '
}
printf 'one\ntwo\nthree\n' | upper | count_lines
printf 'abc\n' | upper
