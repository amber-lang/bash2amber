#!/bin/bash
outer() {
  inner_fn() { echo "inner"; }
  inner_fn
}
outer
