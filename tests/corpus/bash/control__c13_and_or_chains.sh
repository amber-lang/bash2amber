#!/bin/bash
true && echo "one"
false && echo "two"
false || echo "three"
true || echo "four"
[ -d /nonexistent_dir_xyz ] && echo "dir" || echo "no dir"
false || false || echo "chained"
true && false || echo "fallback"
