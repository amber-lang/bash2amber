log_run() {
  echo "[run] $*"
  "$@"
  local rc=$?
  echo "[rc=$rc]"
  return $rc
}
log_run printf '%s|' "a b" "c"; echo
log_run ls /nonexistent_dir_xyz_42 2>/dev/null
log_run echo "quoted  spaces" "  end"
