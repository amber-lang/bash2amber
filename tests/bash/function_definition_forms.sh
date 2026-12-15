f() ( echo "subshell body" )
f
g() { return -2; }
g; echo "rc=$?"
noisy() { echo "hidden"; } >/dev/null
noisy
util::hi() {
  echo hi
}
util::hi
