#!/bin/bash
outer() {
  echo "outer start"
  inner "$1"
  echo "outer end"
}
inner() {
  echo "inner got $1"
}
outer 7
