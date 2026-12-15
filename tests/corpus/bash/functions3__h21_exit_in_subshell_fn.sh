#!/bin/bash
risky() {
  echo "partial"
  exit 4
}
out=$(risky)
echo "captured=[$out] status=$?"
risky | cat
echo "pipeline status=${PIPESTATUS[0]}"
