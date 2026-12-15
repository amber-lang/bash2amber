#!/bin/bash
# Compare dotted package versions (with optional -rc suffix) and report upgrades
# returns: 0 equal, 1 a>b, 2 a<b
vcmp() {
    local a=$1 b=$2
    local IFS=.
    local -a pa pb
    read -ra pa <<< "${a%%-*}"
    read -ra pb <<< "${b%%-*}"
    local i len=${#pa[@]}
    (( ${#pb[@]} > len )) && len=${#pb[@]}
    for (( i = 0; i < len; i++ )); do
        local x=${pa[i]:-0} y=${pb[i]:-0}
        if (( x > y )); then return 1; fi
        if (( x < y )); then return 2; fi
    done
    # same numeric part: release beats prerelease
    local ra=""; [[ $a == *-* ]] && ra=${a#*-}
    local rb=""; [[ $b == *-* ]] && rb=${b#*-}
    if [[ -z $ra && -n $rb ]]; then return 1; fi
    if [[ -n $ra && -z $rb ]]; then return 2; fi
    if [[ $ra > $rb ]]; then return 1; fi
    if [[ $ra < $rb ]]; then return 2; fi
    return 0
}

installed=(
    "libfoo 1.2.9"
    "libbar 2.0.0-rc1"
    "libbaz 0.9"
    "libqux 3.1.4"
)
available=(
    "libfoo 1.10.0"
    "libbar 2.0.0"
    "libbaz 0.9.0"
    "libqux 3.1.4-beta"
)

for i in "${!installed[@]}"; do
    read -r name cur <<< "${installed[i]}"
    read -r _ new <<< "${available[i]}"
    vcmp "$new" "$cur"
    case $? in
        0) status="up to date" ;;
        1) status="UPGRADE" ;;
        2) status="downgrade?" ;;
    esac
    printf '%-8s %-10s -> %-10s %s\n' "$name" "$cur" "$new" "$status"
done

vcmp 1.2.3 1.2.3; echo "1.2.3 vs 1.2.3 -> $?"
vcmp 1.2 1.2.0; echo "1.2 vs 1.2.0 -> $?"
vcmp 2.0.0-rc2 2.0.0-rc10; echo "rc2 vs rc10 -> $?"
