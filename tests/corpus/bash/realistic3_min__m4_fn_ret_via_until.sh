n=0
f() { n=$((n+1)); if (( n < 2 )); then return 1; fi; echo ok; }
g() { until "$@"; do :; done; echo done; }
g f
