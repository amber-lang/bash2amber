#!/bin/bash
banner() { echo "build-2026-release-candidate"; }
status_word() { echo "pending"; }
if [[ $(banner) == *release* ]]; then echo "release build"; fi
if [ "$(status_word)" = pending ] && [[ -n $(banner) ]]; then echo "waiting"; fi
case "$(status_word)" in
  pen*) echo "glob-case hit" ;;
  *) echo "miss" ;;
esac
