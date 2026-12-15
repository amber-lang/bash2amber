#!/bin/bash
list_items() {
  for item in "$@"; do
    echo "item: $item"
  done
}
list_items apple banana "cherry pie"
