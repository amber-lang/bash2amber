#!/bin/bash
name="global"
inner() {
  local name="inner"
  echo "inner sees $name"
  outer2
}
outer2() {
  echo "outer2 sees $name"
}
outer() {
  local name="outer"
  inner
  echo "outer after inner: $name"
}
outer
echo "global: $name"
