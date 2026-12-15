#!/bin/bash
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
mkdir -p "$root/docs/guide" "$root/img"
touch "$root/docs/index.md" "$root/docs/guide/setup.md" "$root/img/logo.png"

cat > "$root/docs/index.md" <<'MD'
# Index
See [setup](guide/setup.md) and [the logo](../img/logo.png).
Broken: [gone](guide/removed.md), also [x](missing.md#anchor).
External [site](https://example.com/a(b)) is skipped.
MD

link_re='\[([^]]*)\]\(([^)]*)\)'
checked=0
broken=0
while IFS= read -r line; do
    rest=$line
    while [[ $rest =~ $link_re ]]; do
        label=${BASH_REMATCH[1]}
        target=${BASH_REMATCH[2]}
        rest=${rest#*"${BASH_REMATCH[0]}"}
        case $target in
            http*|mailto:*) continue ;;
        esac
        target=${target%%#*}
        (( checked++ ))
        path="$root/docs/$target"
        if [[ -e $path ]]; then
            printf 'ok     %-12s %s\n' "$label" "$target"
        else
            printf 'BROKEN %-12s %s\n' "$label" "$target"
            (( broken++ ))
        fi
    done
done < "$root/docs/index.md"
echo "checked=$checked broken=$broken"
(( broken == 0 ))
