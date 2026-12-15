#!/bin/bash
# Parse a passwd-like file: group users by shell, report system vs human accounts
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
cat > "$tmp" <<'DATA'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
alice:x:1000:1000:Alice Smith,,,:/home/alice:/bin/bash
bob:x:1001:1000:Bob:/home/bob:/bin/zsh
# comment line
svc:x:999:999:service:/var/lib/svc:/usr/sbin/nologin
carol:x:1002:1002:Carol Jones:/home/carol:/bin/sh
DATA

declare -A by_shell
declare -a system_users=()
human=0
while IFS=: read -r user _ uid gid gecos home shell; do
    [[ -z "$user" || "$user" == \#* ]] && continue
    by_shell[$shell]+="$user "
    if (( uid < 1000 )); then
        system_users+=("$user")
    else
        (( human++ ))
        name=${gecos%%,*}
        echo "human: ${user} (${name:-?}) uid=$uid home=$home"
    fi
done < "$tmp"

echo "system accounts: ${#system_users[@]} -> ${system_users[*]}"
echo "human accounts: $human"
for sh in "${!by_shell[@]}"; do
    :
done
for sh in $(printf '%s\n' "${!by_shell[@]}" | sort); do
    members=(${by_shell[$sh]})
    printf '%-20s %d: %s\n' "$sh" "${#members[@]}" "${members[*]}"
done
