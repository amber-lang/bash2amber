#!/bin/bash
if [ "1" = "1" ]; then
  early() { echo "early defined"; }
fi
early
outer() {
  inner_fn() { echo "inner from outer"; }
  inner_fn
}
outer
inner_fn
