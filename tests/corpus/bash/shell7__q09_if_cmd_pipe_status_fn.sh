#!/bin/bash
check() {
  ls /nonexistent_dir_zz 2>/dev/null | grep -q .
}
if check; then echo "has entries"; else echo "empty or missing"; fi
if ! echo "abc" | grep -q b; then echo "no b"; else echo "has b"; fi
