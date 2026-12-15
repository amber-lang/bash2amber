#!/bin/bash
set -e
grab() {
  local x=$(echo ok; false)
  echo "x=$x"
}
grab
echo "after grab"
