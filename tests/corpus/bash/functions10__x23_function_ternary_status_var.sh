#!/bin/bash
ok() { return $(( $1 > 5 ? 0 : 1 )); }
ok 9; echo "a=$?"
ok 2; echo "b=$?"
