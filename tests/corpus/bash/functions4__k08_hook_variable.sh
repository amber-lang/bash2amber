on_start() { echo "start: $1"; }
on_done() { echo "done: $1 after ${2:-?}s"; }
hook_start=on_start
hook_done=on_done
run_job() {
  $hook_start "$1"
  sleep 0
  $hook_done "$1" 3
}
run_job build
hook_done=missing_hook
run_job test 2>/dev/null
echo "status=$?"
