#!/bin/bash
try_a() { echo "a"; return 1; }
try_b() { echo "b"; return 0; }
try_c() { echo "c"; return 5; }
try_a || try_b || try_c
echo "status=$?"
try_a || try_c || try_b
echo "status=$?"
