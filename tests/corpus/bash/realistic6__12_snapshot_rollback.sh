#!/bin/bash
# Snapshot and rollback a temp directory using tar
set -e
work=$(mktemp -d)
cd "$work"
mkdir data
echo "v1 config" > data/app.conf
echo "users=10" > data/users.txt

snapshot() {
  local name=$1
  tar -cf "snap_$name.tar" -C data .
  echo "snapshot $name created"
}

rollback() {
  local name=$1
  if [ ! -f "snap_$name.tar" ]; then
    echo "no such snapshot: $name" >&2
    return 1
  fi
  rm -rf data
  mkdir data
  tar -xf "snap_$name.tar" -C data
  echo "rolled back to $name"
}

snapshot base
echo "v2 config" > data/app.conf
echo "extra" > data/new.txt
snapshot changed
ls data | sort
rollback base
ls data | sort
cat data/app.conf
rollback missing || echo "rollback failed as expected"
rm -f data/users.txt
rollback changed
cat data/app.conf
cd /
rm -rf "$work"
