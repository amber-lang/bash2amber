#!/bin/bash
main() {
  helper() { echo "helper $1"; }
  helper one
  helper two
}
main
