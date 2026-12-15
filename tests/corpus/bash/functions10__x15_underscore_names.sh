#!/bin/bash
_log() { echo "[log] $*"; }
_fmt2() { printf '%02d' "$1"; }
fn2() { _log "fn2 got $(_fmt2 "$1")"; }
fn2 7
fn2 12
