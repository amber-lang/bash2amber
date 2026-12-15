#!/bin/bash
val=global
outer() {
  local val=outer
  inner
  echo "outer sees: $val"
}
inner() {
  echo "inner sees: $val"
  val=changed
}
outer
echo "global now: $val"
