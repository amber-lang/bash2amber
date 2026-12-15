#!/bin/bash
# semver compare and sort using a custom comparator
function semver_key {
    local v=${1#v}
    v=${v%%[-+]*}
    local IFS=.
    local -a parts=($v)
    printf '%05d%05d%05d' "${parts[0]:-0}" "${parts[1]:-0}" "${parts[2]:-0}"
}
function is_prerelease {
    [[ $1 == *-* ]] && echo yes || echo no
}
versions=(1.2.10 v1.10.0 1.9.9 2.0.0-rc1 2.0.0 0.9.1 1.2.3-beta)
sorted=$(for v in "${versions[@]}"; do
    echo "$(semver_key "$v") $v"
done | sort | cut -d' ' -f2)
i=1
while read -r v; do
    printf '%2d. %-12s pre=%s\n' "$i" "$v" "$(is_prerelease "$v")"
    ((i++))
done <<< "$sorted"
newest=$(tail -n 1 <<< "$sorted")
echo "newest candidate: ${newest}"
if [ "$(semver_key 1.2.3)" \< "$(semver_key 1.10.0)" ]; then
    echo "1.2.3 < 1.10.0"
fi
