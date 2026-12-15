#!/bin/bash
fail_out() {
  echo "partial"
  exit 5
}
out=$(fail_out)
echo "got [$out] rc=$?"
echo "after"
