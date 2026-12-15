#!/bin/bash
main() {
  helper "from main"
  echo "main done"
}
helper() {
  echo "helper got: $1"
}
main
