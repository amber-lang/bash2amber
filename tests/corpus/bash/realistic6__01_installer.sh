#!/bin/bash
# Fake installer with step functions and a summary, installs into a temp prefix
set -u
PREFIX="$(mktemp -d)"
STEPS_OK=0
STEPS_FAIL=0
declare -a LOG=()

step() {
  local name="$1"; shift
  if "$@" >/dev/null 2>&1; then
    STEPS_OK=$((STEPS_OK + 1))
    LOG+=("ok:$name")
    echo "[ OK ] $name"
  else
    STEPS_FAIL=$((STEPS_FAIL + 1))
    LOG+=("fail:$name")
    echo "[FAIL] $name"
  fi
}

make_dirs() { mkdir -p "$PREFIX/bin" "$PREFIX/share/tool" "$PREFIX/etc"; }
write_bin() {
  cat > "$PREFIX/bin/tool" <<SCRIPT
#!/bin/sh
echo "tool v1.2.3"
SCRIPT
  chmod +x "$PREFIX/bin/tool"
}
write_conf() { printf 'verbose=%s\nprefix=%s\n' 0 "/usr" > "$PREFIX/etc/tool.conf"; }
check_missing() { [ -f "$PREFIX/nope" ]; }

step "create dirs" make_dirs
step "write binary" write_bin
step "write config" write_conf
step "check nope" check_missing

echo "--- summary ---"
echo "ok=$STEPS_OK fail=$STEPS_FAIL total=${#LOG[@]}"
for entry in "${LOG[@]}"; do
  echo "  ${entry%%:*} -> ${entry#*:}"
done
if [ -x "$PREFIX/bin/tool" ]; then
  "$PREFIX/bin/tool"
fi
cat "$PREFIX/etc/tool.conf"
rm -rf "$PREFIX"
[ "$STEPS_FAIL" -eq 0 ] || { echo "install incomplete" >&2; exit 3; }
echo "done"
