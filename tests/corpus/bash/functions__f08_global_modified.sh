#!/bin/bash
counter=0
bump() {
  counter=$((counter + 1))
}
bump
bump
bump
echo "counter=$counter"
