#!/bin/bash
host_name() { echo "node-7"; }
uptime_label() { echo "up"; }
report() {
  local host="$(host_name)" label="$(uptime_label)" both="$(host_name)/$(uptime_label)"
  echo "$host|$label|$both"
}
report
report
