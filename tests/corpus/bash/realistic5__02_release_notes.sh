#!/bin/bash
# Build release notes from fake conventional commit messages
commits='feat(parser): support nested blocks
fix: handle empty input
feat!: drop legacy flag syntax
docs: clarify install steps
fix(cli): exit 2 on bad option
chore: bump deps
perf(lexer): avoid re-scan
Merge branch dev
feat(cli): add --json output'

version="2.0.0"
features=()
fixes=()
breaking=()
other=0

while IFS= read -r msg; do
  [[ $msg == Merge* ]] && continue
  if [[ $msg =~ ^([a-z]+)(\(([a-z]+)\))?(!)?:\ (.*)$ ]]; then
    type=${BASH_REMATCH[1]}
    scope=${BASH_REMATCH[3]}
    bang=${BASH_REMATCH[4]}
    subject=${BASH_REMATCH[5]}
    line="- ${scope:+$scope: }$subject"
    [[ -n $bang ]] && breaking+=("$line")
    case $type in
      feat) features+=("$line") ;;
      fix|perf) fixes+=("$line") ;;
      *) ((other++)) ;;
    esac
  else
    ((other++))
  fi
done <<< "$commits"

print_section() {
  local title=$1; shift
  (( $# == 0 )) && return
  echo
  echo "### $title"
  printf '%s\n' "$@"
}

echo "# Release $version"
print_section "Breaking changes" "${breaking[@]}"
print_section "Features" "${features[@]}"
print_section "Fixes" "${fixes[@]}"
echo
echo "Other commits skipped: $other"
