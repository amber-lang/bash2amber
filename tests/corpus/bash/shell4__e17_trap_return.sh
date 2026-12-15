#!/bin/bash
helper() {
  trap 'echo "return trap fired"' RETURN
  echo "in helper"
}
helper
echo "after helper"
trap - RETURN
echo "done"
