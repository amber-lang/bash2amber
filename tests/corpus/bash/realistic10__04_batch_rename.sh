#!/bin/bash
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$work" || exit 1
for f in "IMG 001.JPG" "img 002.jpeg" "Trip Notes.TXT" "IMG 003.JPG" "clip.Mov"; do
    : > "$f"
done
DRY=${DRY:-1}
n=0
shopt -s nullglob nocaseglob
declare -a plan=()
for f in *.jpg *.jpeg *.txt *.mov; do
    base=${f%.*}
    ext=${f##*.}
    (( n++ ))
    printf -v new 'photo_%03d.%s' "$n" "${ext,,}"
    case ${base,,} in
        trip*) new="${base// /_}.${ext,,}"; new=${new,,} ;;
        clip*) new="video_$n.${ext,,}" ;;
    esac
    if [[ -e $new ]]; then
        echo "collision: $new" >&2
        continue
    fi
    plan+=("$f|$new")
done
shopt -u nocaseglob

for entry in "${plan[@]}"; do
    old=${entry%%|*}
    new=${entry#*|}
    if (( DRY )); then
        printf 'would rename: %-16s -> %s\n' "$old" "$new"
    else
        mv -- "$old" "$new" && printf 'renamed: %s\n' "$new"
    fi
done
echo "planned: ${#plan[@]}"
echo "--- listing after run (dry=$DRY)"
ls -1 | sort
unset DRY
DRY=0
for entry in "${plan[@]}"; do
    old=${entry%%|*}
    new=${entry#*|}
    [[ -e $old ]] && mv -- "$old" "$new"
done
echo "--- now:"
ls -1 | sort
