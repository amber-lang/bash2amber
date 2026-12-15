#!/bin/bash
state_dir=$(mktemp -d)
trap 'rm -rf "$state_dir"' EXIT
state_file="$state_dir/session.state"

save_state() {
    local var
    : > "$state_file"
    for var in "$@"; do
        if [[ -n ${!var+set} ]]; then
            printf '%s=%q\n' "$var" "${!var}" >> "$state_file"
        else
            printf '# %s unset\n' "$var" >> "$state_file"
        fi
    done
}

user_name="O'Neil & Sons"
project="my project/alpha"
tags=("red" "a b" 'quo"te')
retries=3
empty=""
save_state user_name project retries empty missing_one

echo "--- state file"
cat "$state_file"

unset user_name project retries empty
user_name=old
source "$state_file"
echo "restored: user_name=[$user_name] project=[$project]"
echo "retries=[$retries] empty=[${empty-unset}]"

printf 'quoted: %q\n' "$user_name"
echo "len=${#project} upper=${project^^}"

declare -p tags
mapfile -t lines < <(printf '%s\n' "${tags[@]}")
echo "tag lines: ${#lines[@]}"
for t in "${lines[@]}"; do
    printf '[%s]\n' "$t"
done
