#!/bin/bash
name="global"
show() {
  local name="local"
  echo "inside: $name"
  inner
}
inner() {
  echo "inner sees: $name"
}
show
echo "outside: $name"
