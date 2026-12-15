#!/bin/bash
show_pos() {
  echo "before: $# [$*]"
  set -- x y z
  echo "after: $# [$*]"
}
set -- outer1 outer2
show_pos a b c
echo "global: $# [$*]"
